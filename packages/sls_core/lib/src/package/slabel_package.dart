import 'dart:convert';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:crypto/crypto.dart';
import 'package:meta/meta.dart';

import '../document/elements.dart';
import '../document/label_document.dart';
import '../serialization/document_codec.dart';
import '../serialization/json_reader.dart';
import '../validation/document_validator.dart';

const String slabelFormatV1 = 'sls.slabel/v1';

/// Hex SHA-256 of [bytes].
String sha256Hex(List<int> bytes) => sha256.convert(bytes).toString();

/// A binary asset (image) referenced by a document. Its id is the SHA-256 of
/// its bytes, so identical images are stored once.
@immutable
class LabelAsset {
  LabelAsset({required this.bytes, required this.mime}) : id = sha256Hex(bytes);

  final String id;
  final Uint8List bytes;
  final String mime;
}

/// Decoded content of a `.slabel` file.
class SlabelContent {
  SlabelContent(this.document, this.assets);
  final LabelDocument document;
  final Map<String, LabelAsset> assets;
}

/// Thrown when a `.slabel` file is malformed, tampered with or unsafe.
class SlabelIntegrityException implements Exception {
  SlabelIntegrityException(this.reason);
  final String reason;
  @override
  String toString() => 'SlabelIntegrityException: $reason';
}

/// Reads and writes the portable `.slabel` design package:
///
/// ```text
/// manifest.json   format, schema, SHA-256 of document and every asset
/// document.json   the LabelDocument (schema sls.label/v1)
/// assets/<sha256> raw asset bytes
/// ```
///
/// [decode] rejects the file when any hash or size does not match, when it
/// contains unexpected entries or unsafe paths, or when the document fails
/// validation.
class SlabelPackage {
  const SlabelPackage({this.codec = const DocumentCodec()});

  final DocumentCodec codec;

  static const int maxDocumentBytes = 10 * 1024 * 1024;
  static const int maxAssetBytes = 20 * 1024 * 1024;
  static const int maxTotalBytes = 100 * 1024 * 1024;
  static const int maxAssets = 500;
  static const Set<String> allowedMime = {
    'image/png',
    'image/jpeg',
    'image/bmp',
    'image/gif',
    'image/webp',
  };

  Uint8List encode(
    LabelDocument doc, {
    Iterable<LabelAsset> assets = const [],
    DateTime? createdAt,
  }) {
    final used = {
      for (final e in doc.elements)
        if (e is ImageElement) e.assetId,
    };
    final byId = {for (final a in assets) a.id: a};
    final missing = used.difference(byId.keys.toSet());
    if (missing.isNotEmpty) {
      throw ArgumentError('missing assets: ${missing.join(', ')}');
    }
    ensureValid(doc, knownAssets: byId.keys.toSet());
    final docBytes = utf8.encode(codec.encode(doc));
    final included = [for (final id in used) byId[id]!]..sort((a, b) => a.id.compareTo(b.id));
    final manifest = {
      'format': slabelFormatV1,
      'schema': labelSchemaV1,
      'createdAt': (createdAt ?? DateTime.now().toUtc()).toIso8601String(),
      'document': {'path': 'document.json', 'sha256': sha256Hex(docBytes), 'size': docBytes.length},
      'assets': [
        for (final a in included)
          {'id': a.id, 'path': 'assets/${a.id}', 'mime': a.mime, 'size': a.bytes.length},
      ],
    };
    final archive = Archive()
      ..add(ArchiveFile.string('manifest.json', jsonEncode(manifest)))
      ..add(ArchiveFile.bytes('document.json', docBytes));
    for (final a in included) {
      archive.add(ArchiveFile.bytes('assets/${a.id}', a.bytes));
    }
    return ZipEncoder().encodeBytes(archive);
  }

  SlabelContent decode(List<int> bytes) {
    if (bytes.length > maxTotalBytes) {
      throw SlabelIntegrityException('file too large');
    }
    final Archive archive;
    try {
      archive = ZipDecoder().decodeBytes(bytes, verify: true);
    } catch (e) {
      throw SlabelIntegrityException('not a valid zip: $e');
    }
    final entries = <String, ArchiveFile>{};
    for (final f in archive.files) {
      if (!f.isFile) continue;
      final n = f.name;
      if (n.startsWith('/') || n.contains('..') || n.contains('\\')) {
        throw SlabelIntegrityException('unsafe path "$n"');
      }
      if (entries.containsKey(n)) {
        throw SlabelIntegrityException('duplicate entry "$n"');
      }
      entries[n] = f;
    }
    if (entries.length > maxAssets + 2) {
      throw SlabelIntegrityException('too many entries');
    }
    var total = 0;
    Uint8List read(String name, int limit) {
      final f = entries[name];
      if (f == null) throw SlabelIntegrityException('missing "$name"');
      if (f.size > limit) throw SlabelIntegrityException('"$name" too large');
      final data = f.readBytes() ?? Uint8List(0);
      if (data.length > limit) {
        throw SlabelIntegrityException('"$name" too large');
      }
      total += data.length;
      if (total > maxTotalBytes) {
        throw SlabelIntegrityException('content too large');
      }
      return data;
    }

    final JsonReader m;
    final Map<String, LabelAsset> assets = {};
    final LabelDocument doc;
    try {
      m = JsonReader.of(jsonDecode(utf8.decode(read('manifest.json', 1024 * 1024))), 'manifest');
      if (m.str('format') != slabelFormatV1) {
        throw SlabelIntegrityException('unsupported package format');
      }
      final d = m.object('document');
      if (d.str('path') != 'document.json') {
        throw SlabelIntegrityException('bad document path');
      }
      final docBytes = read('document.json', maxDocumentBytes);
      _check(docBytes, d.str('sha256'), d.integer('size'), 'document.json');
      final expected = <String>{'manifest.json', 'document.json'};
      for (final (i, raw) in m.list('assets', maxLength: maxAssets).indexed) {
        final a = JsonReader.of(raw, 'manifest.assets[$i]');
        final id = a.str('id', maxLength: 64);
        final path = a.str('path', maxLength: 200);
        final mime = a.str('mime', maxLength: 64);
        if (path != 'assets/$id') {
          throw SlabelIntegrityException('bad asset path "$path"');
        }
        if (!allowedMime.contains(mime)) {
          throw SlabelIntegrityException('mime "$mime" not allowed');
        }
        if (!expected.add(path)) {
          throw SlabelIntegrityException('duplicate asset "$id"');
        }
        final data = read(path, maxAssetBytes);
        _check(data, id, a.integer('size'), path);
        assets[id] = LabelAsset(bytes: data, mime: mime);
      }
      final extra = entries.keys.toSet().difference(expected);
      if (extra.isNotEmpty) {
        throw SlabelIntegrityException('unexpected entries: ${extra.join(', ')}');
      }
      doc = codec.decode(utf8.decode(docBytes));
    } on SlabelIntegrityException {
      rethrow;
    } on FormatException catch (e) {
      throw SlabelIntegrityException('malformed: ${e.message}');
    }
    try {
      ensureValid(doc, knownAssets: assets.keys.toSet());
    } on DocumentValidationException catch (e) {
      throw SlabelIntegrityException('invalid document: ${e.issues.join(', ')}');
    }
    return SlabelContent(doc, assets);
  }

  static void _check(Uint8List data, String sha, int size, String name) {
    if (data.length != size) {
      throw SlabelIntegrityException('size mismatch for "$name"');
    }
    if (sha256Hex(data) != sha) {
      throw SlabelIntegrityException('checksum mismatch for "$name"');
    }
  }
}
