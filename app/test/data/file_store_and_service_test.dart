import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:sls_app/data/backup/file_store.dart';
import 'package:sls_app/data/db/database.dart';
import 'package:sls_app/data/repositories/asset_repository.dart';
import 'package:sls_app/data/repositories/audit_repository.dart';
import 'package:sls_app/data/repositories/design_repository.dart';
import 'package:sls_app/features/designs/design_service.dart';
import 'package:sls_core/sls_core.dart';
import 'package:sls_layout/sls_layout.dart';

import '../helpers.dart';

void main() {
  late Directory tmp;
  late AppDatabase db;
  late DesignService svc;
  late DesignRepository repo;
  setUp(() async {
    tmp = await Directory.systemTemp.createTemp('sls_test');
    db = memoryDb();
    repo = DesignRepository(db, AuditRepository(db));
    svc = DesignService(repo, AssetRepository(db), FileStore(tmp));
  });
  tearDown(() async {
    await db.close();
    await tmp.delete(recursive: true);
  });

  test('FileStore writes atomically and lists newest first', () async {
    final fs = FileStore(tmp);
    await fs.writeAtomic('b', 'one.slbackup', Uint8List.fromList([1]));
    await Future<void>.delayed(const Duration(milliseconds: 20));
    await fs.writeAtomic('b', 'two.slbackup', Uint8List.fromList([2]));
    final files = await fs.list('b', '.slbackup');
    expect(files.map((f) => f.path.split(Platform.pathSeparator).last), [
      'two.slbackup',
      'one.slbackup',
    ]);
    expect(Directory('${tmp.path}/b').listSync().where((e) => e.path.endsWith('.tmp')), isEmpty);
    expect(() => fs.writeAtomic('b', '../evil', Uint8List(0)), throwsArgumentError);
  });

  test('safeName keeps Arabic and strips separators', () {
    expect(FileStore.safeName('ملصق سعر/1'), 'ملصق_سعر_1');
    expect(FileStore.safeName('   '), 'label');
  });

  test('createBlank enforces the 104 mm width limit', () async {
    final id = await svc.createBlank(name: 'x', width: 5000, height: 2500);
    expect((await repo.load(id))!.canvas.width, 5000);
    expect(() => svc.createBlank(name: 'x', width: 12000, height: 2500), throwsRangeError);
  });

  test('export .slabel then import creates an identical copy with a new id', () async {
    final id = await svc.createFromTemplate(TemplateCatalog.byId('shelf_100x30')!);
    final file = await svc.exportSlabel(id);
    expect(file.path, endsWith('.slabel'));
    expect(await svc.importCandidates(), isNotEmpty);
    final newId = await svc.importSlabel(await file.readAsBytes());
    expect(newId, isNot(id));
    final a = (await repo.load(id))!, b = (await repo.load(newId))!;
    expect(b.copyWith(id: a.id), a);
  });

  test('import rejects a tampered file', () async {
    final id = await svc.createFromTemplate(TemplateCatalog.byId('price_50x25')!);
    final bytes = await (await svc.exportSlabel(id)).readAsBytes();
    bytes[bytes.length ~/ 2] ^= 0xFF;
    await expectLater(svc.importSlabel(bytes), throwsA(isA<SlabelIntegrityException>()));
  });
}
