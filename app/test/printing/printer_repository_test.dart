import 'package:flutter_test/flutter_test.dart';
import 'package:sls_app/data/db/database.dart' hide PrinterProfile;
import 'package:sls_app/data/repositories/audit_repository.dart';
import 'package:sls_app/data/repositories/printer_repository.dart';
import 'package:sls_printing/sls_printing.dart';

import '../helpers.dart';
import 'fakes.dart';

void main() {
  late AppDatabase db;
  late PrinterRepository repo;
  setUp(() {
    db = memoryDb();
    repo = PrinterRepository(db, AuditRepository(db));
  });
  tearDown(() => db.close());

  test('save -> get round-trips printer and profile', () async {
    final s = tcpPrinter();
    await repo.save(s);
    final got = (await repo.get('p1'))!;
    expect(got.info.transportParams, {'host': '192.168.1.50', 'port': '9100'});
    expect(got.info.imageMemoryBytes, 262144);
    expect(got.profile.toJson(), s.profile.toJson());
    expect(got.isDefault, isTrue);
  });

  test('editing replaces the profile; only one default printer', () async {
    await repo.save(tcpPrinter());
    await repo.save(tcpPrinter(id: 'p2'));
    final all = await repo.all();
    expect(all.length, 2);
    expect(all.where((s) => s.isDefault).single.info.id, 'p2');
    final s = tcpPrinter();
    await repo.save(
      PrinterSetup(
        s.info,
        PrinterProfile(
          id: s.profile.id,
          printerId: 'p1',
          name: 'x',
          widthHmm: 10000,
          heightHmm: 15000,
          media: MediaType.blackMark,
          offsetXDots: -8,
        ),
      ),
    );
    final p = (await repo.get('p1'))!.profile;
    expect(p.widthHmm, 10000);
    expect(p.media, MediaType.blackMark);
    expect(p.offsetXDots, -8);
    expect(await db.select(db.printerProfiles).get(), hasLength(2));
  });

  test('delete removes printer and its profile (cascade) and audits', () async {
    await repo.save(tcpPrinter());
    await repo.delete('p1');
    expect(await repo.all(), isEmpty);
    expect(await db.select(db.printerProfiles).get(), isEmpty);
    final actions = (await AuditRepository(db).recent()).map((a) => a.action);
    expect(actions, containsAll(['printer.save', 'printer.delete']));
  });
}
