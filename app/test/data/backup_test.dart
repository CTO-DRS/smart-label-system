import 'dart:convert';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sls_app/data/backup/backup_service.dart';
import 'package:sls_app/data/db/database.dart';
import 'package:sls_app/data/repositories/asset_repository.dart';
import 'package:sls_app/data/repositories/audit_repository.dart';
import 'package:sls_app/data/repositories/design_repository.dart';
import 'package:sls_app/data/repositories/settings_repository.dart';
import 'package:sls_core/sls_core.dart';
import 'package:sls_layout/sls_layout.dart';

import '../helpers.dart';

Uint8List rezip(Uint8List zip, void Function(Map<String, List<int>> f) edit) {
  final a = ZipDecoder().decodeBytes(zip);
  final files = {for (final f in a.files) f.name: f.readBytes()!.toList()};
  edit(files);
  final out = Archive();
  files.forEach((k, v) => out.add(ArchiveFile.bytes(k, v)));
  return ZipEncoder().encodeBytes(out);
}

void main() {
  late AppDatabase src, dst;
  setUp(() {
    src = memoryDb();
    dst = memoryDb();
  });
  tearDown(() async {
    await src.close();
    await dst.close();
  });

  Future<Uint8List> seedAndExport() async {
    final audit = AuditRepository(src);
    final repo = DesignRepository(src, audit);
    await repo.create(TemplateCatalog.byId('price_40x30')!.instantiate(id: 'd1', name: 'سعر'));
    await repo.create(TemplateCatalog.byId('shipping_100x150')!.instantiate(id: 'd2'));
    await AssetRepository(
      src,
    ).put(LabelAsset(bytes: Uint8List.fromList([137, 80, 78, 71, 9, 9]), mime: 'image/png'));
    await SettingsRepository(src).write(SettingsRepository.locale, 'en');
    return BackupService(src, audit).export();
  }

  test('export -> restore into another database preserves everything', () async {
    final bytes = await seedAndExport();
    final svc = BackupService(dst, AuditRepository(dst));
    final summary = svc.inspect(bytes);
    expect(summary.designs, 2);
    await svc.restore(bytes);
    final repo = DesignRepository(dst, AuditRepository(dst));
    expect(await repo.load('d1'), await DesignRepository(src, AuditRepository(src)).load('d1'));
    expect(await repo.load('d2'), isNotNull);
    expect(await SettingsRepository(dst).readString(SettingsRepository.locale), 'en');
    final assets = await dst.select(dst.assets).get();
    expect(assets.single.bytes, [137, 80, 78, 71, 9, 9]);
    final audit = await AuditRepository(dst).recent();
    expect(audit.first.action, 'backup.restore');
  });

  test('restore replaces existing data', () async {
    final bytes = await seedAndExport();
    final repo = DesignRepository(dst, AuditRepository(dst));
    await repo.create(TemplateCatalog.byId('barcode_40x30')!.instantiate(id: 'other'));
    await BackupService(dst, AuditRepository(dst)).restore(bytes);
    expect(await repo.load('other'), isNull);
  });

  test('tampered table is rejected and database untouched', () async {
    final bytes = rezip(await seedAndExport(), (f) {
      final s = utf8.decode(f['tables/designs.json']!).replaceFirst('سعر', 'xxx');
      f['tables/designs.json'] = utf8.encode(s);
    });
    final repo = DesignRepository(dst, AuditRepository(dst));
    await repo.create(TemplateCatalog.byId('barcode_40x30')!.instantiate(id: 'keep'));
    final svc = BackupService(dst, AuditRepository(dst));
    await expectLater(svc.restore(bytes), throwsA(isA<BackupException>()));
    expect(await repo.load('keep'), isNotNull);
  });

  test('design checksum mismatch inside a consistent backup is rejected', () async {
    final bytes = rezip(await seedAndExport(), (f) {
      final rows = jsonDecode(utf8.decode(f['tables/designs.json']!)) as List;
      (rows.first as Map)['checksum_sha256'] = '0' * 64;
      final data = utf8.encode(jsonEncode(rows));
      f['tables/designs.json'] = data;
      final m = jsonDecode(utf8.decode(f['manifest.json']!)) as Map;
      final t = (m['tables'] as Map)['designs'] as Map;
      t['sha256'] = sha256Hex(data);
      t['size'] = data.length;
      f['manifest.json'] = utf8.encode(jsonEncode(m));
    });
    expect(
      () => BackupService(dst, AuditRepository(dst)).inspect(bytes),
      throwsA(isA<BackupException>().having((e) => e.reason, 'r', contains('checksum'))),
    );
  });

  test('unknown column (SQL injection attempt) is rejected', () async {
    final bytes = rezip(await seedAndExport(), (f) {
      final rows = jsonDecode(utf8.decode(f['tables/settings.json']!)) as List;
      (rows.first as Map)['key") VALUES (1); DROP TABLE designs; --'] = 'x';
      final data = utf8.encode(jsonEncode(rows));
      f['tables/settings.json'] = data;
      final m = jsonDecode(utf8.decode(f['manifest.json']!)) as Map;
      final t = (m['tables'] as Map)['settings'] as Map;
      t['sha256'] = sha256Hex(data);
      t['size'] = data.length;
      f['manifest.json'] = utf8.encode(jsonEncode(m));
    });
    expect(
      () => BackupService(dst, AuditRepository(dst)).inspect(bytes),
      throwsA(isA<BackupException>()),
    );
  });

  test('newer schema version and garbage are rejected', () async {
    final bytes = rezip(await seedAndExport(), (f) {
      final m = jsonDecode(utf8.decode(f['manifest.json']!)) as Map;
      m['schemaVersion'] = 99;
      f['manifest.json'] = utf8.encode(jsonEncode(m));
    });
    final svc = BackupService(dst, AuditRepository(dst));
    expect(() => svc.inspect(bytes), throwsA(isA<BackupException>()));
    expect(() => svc.inspect([1, 2, 3]), throwsA(isA<BackupException>()));
  });
}
