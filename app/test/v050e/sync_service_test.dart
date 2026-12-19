import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:sls_app/data/db/database.dart';
import 'package:sls_app/data/repositories/audit_repository.dart';
import 'package:sls_app/data/repositories/design_repository.dart';
import 'package:sls_app/data/repositories/settings_repository.dart';
import 'package:sls_app/features/sync/application/sync_providers.dart';
import 'package:sls_app/features/sync/application/sync_service.dart';
import 'package:sls_layout/sls_layout.dart';
import 'package:sls_team/sls_team.dart';

import '../helpers.dart';

class Dev {
  Dev(int seed) : db = memoryDb() {
    audit = AuditRepository(db);
    sync = SyncService(db, audit, clock: steppingClock(), random: Random(seed));
    designs = DesignRepository(db, audit);
  }
  final AppDatabase db;
  late final AuditRepository audit;
  late final SyncService sync;
  late final DesignRepository designs;

  Future<void> product(String id, String name, int price) => db
      .into(db.products)
      .insertOnConflictUpdate(
        ProductsCompanion.insert(id: id, sku: id, nameAr: name, priceMinor: price, currency: 'SAR'),
      );
  Future<Map<String, int>> prices() async => {
    for (final r in await db.select(db.products).get()) r.nameAr: r.priceMinor,
  };
  Future<Set<String>> designIds() async => {
    for (final r in await (db.select(db.designs)..where((d) => d.deletedAt.isNull())).get()) r.id,
  };
}

void main() {
  late Dev a, b;
  setUp(() {
    a = Dev(1);
    b = Dev(2);
  });
  tearDown(() async {
    await a.db.close();
    await b.db.close();
  });

  test('bundle round trip: designs, products, batches, allowed settings; never secrets', () async {
    await a.designs.create(TemplateCatalog.byId('price_40x30')!.instantiate(id: 'd1', name: 'سعر'));
    await a.product('p1', 'شاي', 500);
    await a.db
        .into(a.db.productBatches)
        .insert(
          ProductBatchesCompanion.insert(
            id: 'b1',
            productId: 'p1',
            expiry: DateTime(2027, 1, 1),
            createdAt: DateTime(2026),
          ),
        );
    final s = SettingsRepository(a.db);
    await s.write(SettingsRepository.themeMode, 'dark');
    await s.write('team.directory', {
      'users': ['hash'],
    });
    await s.write('lan.client_host', {'host': '10.0.0.2'});
    await s.write(SettingsRepository.lanHost, true);
    final bytes = (await a.sync.bundle()).encode();
    final text = utf8.decode(bytes);
    for (final secret in [
      'team.directory',
      'lan.client_host',
      'lan.host_enabled',
      'sync.ledger',
      'sync.device_id',
    ]) {
      expect(text, isNot(contains(secret)), reason: secret);
    }
    final o = await b.sync.importBundle(bytes);
    expect(o.applied, 4);
    expect(await b.designIds(), {'d1'});
    expect((await b.designs.load('d1'))!.name, 'سعر');
    expect(await b.prices(), {'شاي': 500});
    expect((await b.db.select(b.db.productBatches).get()).single.productId, 'p1');
    expect(await SettingsRepository(b.db).readString(SettingsRepository.themeMode), 'dark');
    expect(await SettingsRepository(b.db).read('team.directory'), isNull);
    // Idempotent: the same file again changes nothing, and B's own state is stable.
    expect((await b.sync.importBundle(bytes)).applied, 0);
    expect((await a.sync.importBundle((await b.sync.bundle()).encode())).applied, 0);
    expect(() => a.sync.importBundle(bytes), throwsA(isA<SyncBundleException>()));
  });

  test('edits and deletes travel both ways; concurrent edit: latest wins on both', () async {
    await a.product('p1', 'شاي', 500);
    await a.designs.create(TemplateCatalog.byId('price_40x30')!.instantiate(id: 'd1', name: 'سعر'));
    await b.sync.importBundle((await a.sync.bundle()).encode());
    // B deletes the design and changes the price; A sees both.
    await b.designs.softDelete('d1');
    await b.product('p1', 'شاي', 650);
    await a.sync.importBundle((await b.sync.bundle()).encode());
    expect(await a.designIds(), isEmpty);
    expect(await a.prices(), {'شاي': 650});
    // Both edit p1 from the same version; B's clock is later.
    await a.product('p1', 'شاي', 700);
    await a.sync.snapshot();
    await b.sync.snapshot(); // B's clock moves on
    await b.sync.snapshot();
    await b.product('p1', 'شاي', 800);
    final ab = await a.sync.importBundle((await b.sync.bundle()).encode());
    expect(ab.conflicts, 1);
    await b.sync.importBundle((await a.sync.bundle()).encode());
    expect(await a.prices(), await b.prices());
    expect(await a.prices(), {'شاي': 800});
  });

  test('folder sync writes this device file and merges the others', () async {
    final dir = await Directory.systemTemp.createTemp('sls_sync');
    addTearDown(() => dir.delete(recursive: true));
    await a.product('p1', 'تمر', 1800);
    await b.product('p2', 'حليب', 550);
    await syncFolder(a.sync, dir.path); // A's file only
    final r = await syncFolder(b.sync, dir.path);
    expect(r.files, 1);
    expect(await b.prices(), {'تمر': 1800, 'حليب': 550});
    await File(p.join(dir.path, 'junk.slsync')).writeAsString('{"format":"x"}');
    final r2 = await syncFolder(a.sync, dir.path);
    expect(r2.bad, ['junk.slsync']);
    expect(await a.prices(), {'تمر': 1800, 'حليب': 550});
  });

  test('LAN host exchange: merges the phone records and answers with what it lacks', () async {
    await a.product('p1', 'شاي', 500); // PC
    await b.product('p2', 'قهوة', 2500); // phone
    final host = LanSyncHost((_) => a.sync);
    final back = await host.exchange('هاتف', [for (final r in await b.sync.snapshot()) r.toJson()]);
    await b.sync.merge([for (final r in back) SyncRecord.fromJson(r)], from: 'lan');
    expect(await a.prices(), {'شاي': 500, 'قهوة': 2500});
    expect(await b.prices(), {'شاي': 500, 'قهوة': 2500});
    final audit = await a.audit.recent(actionPrefix: 'sync');
    expect(jsonDecode(audit.first.detailsJson)['from'], 'lan:هاتف');
  });
}
