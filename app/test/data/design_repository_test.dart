import 'package:flutter_test/flutter_test.dart';
import 'package:sls_app/data/db/database.dart';
import 'package:sls_app/data/repositories/audit_repository.dart';
import 'package:sls_app/data/repositories/design_repository.dart';
import 'package:sls_core/sls_core.dart';
import 'package:sls_layout/sls_layout.dart';

import '../helpers.dart';

void main() {
  late AppDatabase db;
  late DesignRepository repo;
  late AuditRepository audit;
  final template = TemplateCatalog.byId('product_50x25')!;

  setUp(() {
    db = memoryDb();
    final clock = steppingClock();
    audit = AuditRepository(db, clock: clock);
    repo = DesignRepository(db, audit, clock: clock, keepAutosaves: 3);
  });
  tearDown(() => db.close());

  test('create -> load returns identical document (no loss)', () async {
    final doc = template.instantiate(id: 'd1', name: 'حليب');
    await repo.create(doc, categoryId: 'cat_product');
    expect(await repo.load('d1'), doc);
    final revs = await repo.revisions('d1');
    expect(revs.single.revisionNo, 1);
    expect(revs.single.reason, 'manual');
    final row = await (db.select(db.designs)..where((d) => d.id.equals('d1'))).getSingle();
    expect(row.widthUm, 50000);
    expect(row.schemaVersion, 'sls.label/v1');
  });

  test('save appends revisions; unchanged autosave is a no-op', () async {
    final doc = template.instantiate(id: 'd1');
    await repo.create(doc);
    expect(await repo.save(doc), 1, reason: 'unchanged');
    final moved = doc.mapElements([
      doc.elements.first.id,
    ], (e) => e.withCommon(frame: e.frame.translate(100, 0)));
    expect(await repo.save(moved), 2);
    expect(await repo.load('d1'), moved);
    expect(
      await repo.save(moved, reason: RevisionReason.manual),
      3,
      reason: 'manual always records',
    );
  });

  test('autosave revisions are pruned to keepAutosaves, manual kept', () async {
    var doc = template.instantiate(id: 'd1');
    await repo.create(doc);
    for (var i = 0; i < 6; i++) {
      doc = doc.copyWith(name: 'v$i');
      await repo.save(doc);
    }
    final revs = await repo.revisions('d1');
    expect(revs.where((r) => r.reason == 'autosave'), hasLength(3));
    expect(revs.where((r) => r.reason == 'manual'), hasLength(1));
    expect(revs.first.revisionNo, 7);
  });

  test('invalid documents are refused and nothing is written', () async {
    final doc = template.instantiate(id: 'd1');
    await repo.create(doc);
    await expectLater(
      repo.save(doc.copyWith(name: '')),
      throwsA(isA<DocumentValidationException>()),
    );
    expect((await repo.load('d1'))!.name, doc.name);
    expect(await repo.revisions('d1'), hasLength(1));
  });

  test('tampered row is detected by checksum', () async {
    await repo.create(template.instantiate(id: 'd1'));
    await db.customStatement(
      "UPDATE designs SET document_json = replace(document_json, 'e1', 'zz') WHERE id = 'd1'",
    );
    await expectLater(repo.load('d1'), throwsFormatException);
  });

  test('soft delete hides from recent list; undelete restores', () async {
    await repo.create(template.instantiate(id: 'd1'));
    await repo.create(template.instantiate(id: 'd2'));
    expect((await repo.watchRecent().first).map((d) => d.id), ['d2', 'd1']);
    await repo.softDelete('d1');
    expect((await repo.watchRecent().first).map((d) => d.id), ['d2']);
    expect(await repo.load('d1'), isNull);
    await repo.undelete('d1');
    expect((await repo.watchRecent().first).map((d) => d.id).toSet(), {'d1', 'd2'});
    final recent = await repo.watchRecent().first;
    expect(recent.firstWhere((d) => d.id == 'd1').templateId, 'product_50x25');
  });

  test('restoreRevision brings back old content as a new revision', () async {
    final doc = template.instantiate(id: 'd1');
    await repo.create(doc);
    await repo.save(doc.copyWith(name: 'changed'));
    final restored = await repo.restoreRevision('d1', 1);
    expect(restored.name, doc.name);
    expect((await repo.load('d1'))!.name, doc.name);
    expect((await repo.revisions('d1')).first.reason, 'restore');
  });

  test('audit entries are written for create/delete', () async {
    await repo.create(template.instantiate(id: 'd1'));
    await repo.softDelete('d1');
    final actions = (await audit.recent()).map((a) => a.action).toList();
    expect(actions, containsAll(['design.create', 'design.delete']));
  });
}
