import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:sls_core/sls_core.dart';

import '../db/database.dart';
import 'audit_repository.dart';

/// Lightweight row for lists (no document JSON).
class DesignSummary {
  const DesignSummary({
    required this.id,
    required this.name,
    required this.width,
    required this.height,
    required this.updatedAt,
    this.templateId,
    this.thumbnail,
    this.document,
  });

  final String id;
  final String name;

  /// Size in hmm.
  final int width;
  final int height;
  final DateTime updatedAt;
  final String? templateId;

  /// Cached PNG rendered by the label painter (see ThumbnailService).
  final Uint8List? thumbnail;

  /// The decoded design for live previews; `null` if it cannot be decoded.
  final LabelDocument? document;
}

enum RevisionReason { autosave, manual, restore }

/// Persists [LabelDocument]s. Every save is one SQLite transaction that
/// updates the design row and appends a revision, so a crash can never leave
/// a half-written design.
class DesignRepository {
  DesignRepository(this._db, this._audit, {DateTime Function()? clock, this.keepAutosaves = 30})
    : _now = clock ?? DateTime.now;

  final AppDatabase _db;
  final AuditRepository _audit;
  final DateTime Function() _now;
  final int keepAutosaves;
  static const _codec = DocumentCodec();

  Stream<List<DesignSummary>> watchRecent({int limit = 50, String kind = 'design'}) {
    final q = _db.select(_db.designs)
      ..where((d) => d.deletedAt.isNull() & d.kind.equals(kind))
      ..orderBy([(d) => OrderingTerm.desc(d.updatedAt)])
      ..limit(limit);
    return q.watch().map((rows) => rows.map(_summary).toList());
  }

  DesignSummary _summary(Design d) => DesignSummary(
    id: d.id,
    name: d.name,
    width: d.widthUm ~/ 10,
    height: d.heightUm ~/ 10,
    updatedAt: d.updatedAt,
    templateId: _templateId(d.documentJson),
    thumbnail: d.thumbnail,
    document: _tryDecode(d.documentJson),
  );

  LabelDocument? _tryDecode(String json) {
    try {
      return _codec.decode(json);
    } on Object {
      return null;
    }
  }

  /// Stores a rendered preview PNG (best-effort cache; never affects saves).
  Future<void> setThumbnail(String id, Uint8List png) => (_db.update(
    _db.designs,
  )..where((d) => d.id.equals(id))).write(DesignsCompanion(thumbnail: Value(png)));

  static String? _templateId(String json) {
    final m = RegExp(r'"templateId":"([a-z0-9_]+)"').firstMatch(json);
    return m?.group(1);
  }

  /// Loads and decodes a design. Throws [FormatException] if the stored JSON
  /// is corrupt or its checksum does not match.
  Future<LabelDocument?> load(String id) async {
    final row = await (_db.select(
      _db.designs,
    )..where((d) => d.id.equals(id) & d.deletedAt.isNull())).getSingleOrNull();
    if (row == null) return null;
    if (documentChecksum(row.documentJson) != row.checksumSha256) {
      throw FormatException('checksum mismatch for design $id');
    }
    return _codec.decode(row.documentJson);
  }

  /// The user's own templates («قوالبي»): rows with `kind = 'template'`.
  Stream<List<DesignSummary>> watchTemplates() => watchRecent(limit: 200, kind: 'template');

  Future<void> create(LabelDocument doc, {String? categoryId, String kind = 'design'}) async {
    ensureValid(doc);
    final json = _codec.encode(doc);
    final now = _now();
    await _db.transaction(() async {
      await _db
          .into(_db.designs)
          .insert(
            DesignsCompanion.insert(
              id: doc.id,
              name: doc.name,
              kind: Value(kind),
              categoryId: Value(categoryId),
              widthUm: doc.canvas.width * 10,
              heightUm: doc.canvas.height * 10,
              documentJson: json,
              schemaVersion: labelSchemaV1,
              checksumSha256: documentChecksum(json),
              createdAt: now,
              updatedAt: now,
            ),
          );
      await _insertRevision(doc.id, 1, json, RevisionReason.manual, now);
      await _audit.append('design.create', 'design', doc.id);
    });
  }

  /// Saves [doc] as a new revision. Returns the revision number, or the
  /// current one when nothing changed.
  Future<int> save(LabelDocument doc, {RevisionReason reason = RevisionReason.autosave}) async {
    ensureValid(doc);
    final json = _codec.encode(doc);
    final checksum = documentChecksum(json);
    return _db.transaction(() async {
      final row = await (_db.select(
        _db.designs,
      )..where((d) => d.id.equals(doc.id))).getSingleOrNull();
      if (row == null) throw StateError('design ${doc.id} not found');
      final last = await _lastRevisionNo(doc.id);
      if (row.checksumSha256 == checksum && reason == RevisionReason.autosave) {
        return last;
      }
      final now = _now();
      await (_db.update(_db.designs)..where((d) => d.id.equals(doc.id))).write(
        DesignsCompanion(
          name: Value(doc.name),
          widthUm: Value(doc.canvas.width * 10),
          heightUm: Value(doc.canvas.height * 10),
          documentJson: Value(json),
          checksumSha256: Value(checksum),
          updatedAt: Value(now),
          deletedAt: const Value(null),
        ),
      );
      final no = last + 1;
      await _insertRevision(doc.id, no, json, reason, now);
      if (reason != RevisionReason.autosave) {
        await _audit.append('design.save', 'design', doc.id, {
          'revision': no,
          'reason': reason.name,
        });
      }
      await _pruneAutosaves(doc.id);
      return no;
    });
  }

  Future<int> _lastRevisionNo(String id) async {
    final max = _db.designRevisions.revisionNo.max();
    final q = _db.selectOnly(_db.designRevisions)
      ..addColumns([max])
      ..where(_db.designRevisions.designId.equals(id));
    return (await q.getSingle()).read(max) ?? 0;
  }

  Future<void> _insertRevision(String id, int no, String json, RevisionReason r, DateTime at) => _db
      .into(_db.designRevisions)
      .insert(
        DesignRevisionsCompanion.insert(
          designId: id,
          revisionNo: no,
          documentJson: json,
          reason: r.name,
          createdAt: at,
        ),
      );

  Future<void> _pruneAutosaves(String id) async {
    final keep = _db.select(_db.designRevisions)
      ..where((r) => r.designId.equals(id) & r.reason.equals('autosave'))
      ..orderBy([(r) => OrderingTerm.desc(r.revisionNo)])
      ..limit(keepAutosaves);
    final keepIds = (await keep.get()).map((r) => r.id).toList();
    await (_db.delete(_db.designRevisions)..where(
          (r) => r.designId.equals(id) & r.reason.equals('autosave') & r.id.isNotIn(keepIds),
        ))
        .go();
  }

  Future<List<DesignRevision>> revisions(String id) =>
      (_db.select(_db.designRevisions)
            ..where((r) => r.designId.equals(id))
            ..orderBy([(r) => OrderingTerm.desc(r.revisionNo)]))
          .get();

  /// Decodes one stored revision without changing anything (reprints).
  Future<LabelDocument> loadRevision(String id, int revisionNo) async {
    final rev = await (_db.select(
      _db.designRevisions,
    )..where((r) => r.designId.equals(id) & r.revisionNo.equals(revisionNo))).getSingle();
    return _codec.decode(rev.documentJson);
  }

  /// Latest revision number of a design (0 when none).
  Future<int> currentRevision(String id) => _lastRevisionNo(id);

  /// Makes an old revision current again (recorded as a new revision).
  Future<LabelDocument> restoreRevision(String id, int revisionNo) async {
    final doc = await loadRevision(id, revisionNo);
    await save(doc, reason: RevisionReason.restore);
    return doc;
  }

  Future<void> rename(String id, String name) async {
    final doc = await load(id);
    if (doc == null) return;
    await save(doc.copyWith(name: name.trim()), reason: RevisionReason.manual);
  }

  Future<void> softDelete(String id) async {
    await _db.transaction(() async {
      await (_db.update(
        _db.designs,
      )..where((d) => d.id.equals(id))).write(DesignsCompanion(deletedAt: Value(_now())));
      await _audit.append('design.delete', 'design', id);
    });
  }

  Future<void> undelete(String id) async {
    await (_db.update(
      _db.designs,
    )..where((d) => d.id.equals(id))).write(const DesignsCompanion(deletedAt: Value(null)));
    await _audit.append('design.undelete', 'design', id);
  }
}

/// SHA-256 of the UTF-8 bytes of a stored document.
String documentChecksum(String json) => sha256Hex(utf8.encode(json));
