import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:sls_app/data/db/database.dart' hide PrinterProfile;
import 'package:sls_app/data/repositories/audit_repository.dart';
import 'package:sls_app/data/repositories/design_repository.dart';
import 'package:sls_app/data/repositories/print_job_repository.dart';
import 'package:sls_app/data/repositories/printer_repository.dart';
import 'package:sls_app/features/printing/application/print_service.dart';
import 'package:sls_app/features/printing/application/test_label.dart';
import 'package:sls_core/sls_core.dart';
import 'package:sls_layout/sls_layout.dart';
import 'package:sls_printing/sls_printing.dart';

import '../helpers.dart';
import 'fakes.dart';

void main() {
  late AppDatabase db;
  late PrintService service;
  late MemoryTransport transport;
  late DesignRepository designs;
  late PrintJobRepository jobs;

  setUp(() async {
    db = memoryDb();
    final audit = AuditRepository(db);
    designs = DesignRepository(db, audit);
    jobs = PrintJobRepository(db, audit);
    final printers = PrinterRepository(db, audit);
    await printers.save(tcpPrinter());
    transport = MemoryTransport();
    service = PrintService(
      designs: designs,
      jobs: jobs,
      printers: printers,
      audit: audit,
      rasterizerFor: (_) async => BoxRasterizer(),
      transportFor: (_) => transport,
    );
  });
  tearDown(() => db.close());

  Future<LabelDocument> design() async {
    final doc = TemplateCatalog.byId('product_50x25')!.instantiate(id: 'd1', name: 'حليب');
    await designs.create(doc);
    return doc;
  }

  test('prepare -> print sends EPL2, logs the job with path and hash', () async {
    final doc = await design();
    final job = await service.prepare(doc, tcpPrinter(), copies: 3);
    final text = latin1.decode(job.bytes);
    expect(text, startsWith('\nq400\nQ200,24\n'));
    expect(text, endsWith('P3\n'));
    expect(job.preview.width, 400);
    final id = await service.printDesign(job);
    expect(transport.sent.single, job.bytes);
    expect(transport.closed, 1);
    final row = await (db.select(db.printJobs)..where((j) => j.id.equals(id))).getSingle();
    expect(row.status, 'done');
    expect(row.pathUsed, job.plan.path.name);
    expect(row.payloadSha256, job.sha256Hex);
    expect(row.copies, 3);
    expect(row.revisionNo, greaterThanOrEqualTo(1));
  });

  test('transport failure is logged as failed and rethrown', () async {
    final doc = await design();
    final failing = MemoryTransport(fail: true);
    final s = PrintService(
      designs: designs,
      jobs: jobs,
      printers: PrinterRepository(db, AuditRepository(db)),
      audit: AuditRepository(db),
      rasterizerFor: (_) async => BoxRasterizer(),
      transportFor: (_) => failing,
    );
    final job = await s.prepare(doc, tcpPrinter());
    await expectLater(s.printDesign(job), throwsA(isA<TransportException>()));
    final row = await db.select(db.printJobs).getSingle();
    expect(row.status, 'failed');
    expect(row.error, contains('printer offline'));
    expect(failing.opened, 1);
  });

  test('reprint rebuilds identical bytes from the stored revision + profile', () async {
    final doc = await design();
    final first = await service.prepare(doc, tcpPrinter());
    await service.printDesign(first);
    // Edit the design afterwards: the reprint must still use the old one.
    await designs.save(doc.copyWith(name: 'changed', elements: const []));
    final view = (await jobs.watchRecent().first).single;
    final again = await service.prepareReprint(view);
    expect(again.bytes, first.bytes);
    await service.printDesign(again);
    final rows = await db.select(db.printJobs).get();
    expect(rows.map((r) => r.revisionNo).toSet().length, 1);
  });

  test('test label: ruler/frame native, Arabic sample and QR as bitmaps', () async {
    final s = tcpPrinter();
    final doc = buildTestLabel(s.profile, s.info);
    final job = await service.prepare(doc, s);
    final arabic = doc.elements.whereType<TextElement>().firstWhere(
      (e) => e.text.contains('اختبار'),
    );
    final d = {for (final x in job.plan.decisions) x.elementId: x};
    expect(d[arabic.id]!.path, ElementPath.raster);
    expect(d[doc.elements.whereType<QrElement>().single.id]!.path, ElementPath.raster);
    expect(job.plan.items.whereType<NativeFill>().length, greaterThan(50)); // ruler ticks
    expect(job.plan.path, PrintPath.hybrid);
  });

  test('ZPL printer gets a ZPL job', () async {
    final doc = await design();
    final base = tcpPrinter();
    final zpl = PrinterSetup(
      PrinterInfo(
        id: 'p1',
        displayName: 'ZPL',
        model: 'ZD',
        language: PrinterLanguage.zpl,
        transport: TransportKind.tcp,
        transportParams: const {'host': 'h'},
        dpi: 203,
        maxWidthDots: 832,
      ),
      base.profile,
    );
    final job = await service.prepare(doc, zpl);
    expect(ascii.decode(job.bytes), contains('^XA'));
  });
}
