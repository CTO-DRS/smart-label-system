import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:sls_app/data/db/database.dart' hide PrinterProfile;
import 'package:sls_app/data/repositories/audit_repository.dart';
import 'package:sls_app/data/repositories/design_repository.dart';
import 'package:sls_app/data/repositories/print_job_repository.dart';
import 'package:sls_app/data/repositories/printer_repository.dart';
import 'package:sls_app/features/printing/application/label_output.dart';
import 'package:sls_app/features/printing/application/print_service.dart';
import 'package:sls_app/features/printing/application/system_print_pdf.dart';
import 'package:sls_core/sls_core.dart';
import 'package:sls_layout/sls_layout.dart';
import 'package:sls_printing/sls_printing.dart';

import '../helpers.dart';
import 'fakes.dart';

void main() {
  late AppDatabase db;
  late PrinterRepository printers;
  late PrintService service;
  late MemoryTransport transport;
  late FakeSystemPrinter system;
  late DesignRepository designs;

  setUp(() async {
    db = memoryDb();
    final audit = AuditRepository(db);
    designs = DesignRepository(db, audit);
    printers = PrinterRepository(db, audit);
    transport = MemoryTransport();
    system = FakeSystemPrinter();
    service = PrintService(
      designs: designs,
      jobs: PrintJobRepository(db, audit),
      printers: printers,
      audit: audit,
      rasterizerFor: (_) async => BoxRasterizer(),
      transportFor: (_) => transport,
      systemPrinterFor: (_) => system,
    );
  });
  tearDown(() => db.close());

  Future<LabelDocument> design() async {
    final doc = TemplateCatalog.byId('product_50x25')!.instantiate(id: 'd1', name: 'حليب');
    await designs.create(doc);
    return doc;
  }

  test('TSPL printer: job bytes are TSPL with CR LF lines', () async {
    await printers.save(printerIn(PrinterLanguage.tspl));
    final job = await service.prepare(await design(), printerIn(PrinterLanguage.tspl), copies: 2);
    final s = latin1.decode(job.bytes);
    expect(s, startsWith('SIZE 50 mm,25 mm\r\nGAP 3 mm,0 mm\r\n'));
    expect(s, endsWith('PRINT 1,2\r\n'));
    await service.printDesign(job);
    expect(transport.sent.single, job.bytes);
  });

  test('ESC/POS printer: one raster band stream, full-label plan', () async {
    final job = await service.prepare(await design(), printerIn(PrinterLanguage.escpos));
    expect(job.bytes.sublist(0, 2), [0x1B, 0x40]);
    expect(job.plan.path, PrintPath.raster);
  });

  test('system driver: pages go to the OS printer, not the transport', () async {
    await printers.save(printerIn(PrinterLanguage.systemDriver));
    final job = await service.prepare(
      await design(),
      printerIn(PrinterLanguage.systemDriver),
      copies: 3,
    );
    expect(job.plan.decisions.every((d) => d.reason == 'language_raster_only'), isTrue);
    await service.printDesign(job);
    expect(transport.sent, isEmpty);
    final page = system.printed.single.single;
    expect((page.widthHmm, page.heightHmm, page.copies, page.dpi), (5000, 2500, 3, 203));
    expect((page.bitmap.width, page.bitmap.height), (400, 200));
    // The logged payload is the packed label, once per copy.
    expect(job.bytes.length, 50 * 200 * 3);
  });

  test('test label goes through the right path and is audited', () async {
    await service.sendTestLabel(printerIn(PrinterLanguage.systemDriver));
    expect(system.printed, hasLength(1));
    await service.sendTestLabel(printerIn(PrinterLanguage.tspl));
    expect(latin1.decode(transport.sent.single), contains('CLS\r\n'));
    final audit = await db.select(db.auditLog).get();
    expect(audit.where((a) => a.action == 'printer.test_label'), hasLength(2));
  });

  test('label PDF: one page per copy at the label size', () async {
    final bmp = MonoBitmap(16, 8)..fillRect(0, 0, 8, 8);
    final pdf = await buildLabelPdf([
      SystemPrintPage(bitmap: bmp, widthHmm: 5000, heightHmm: 2500, dpi: 203, copies: 2),
    ]);
    final text = latin1.decode(pdf);
    expect(text, startsWith('%PDF-'));
    expect(RegExp(r'/Type\s*/Page[^s]').allMatches(text).length, 2);
    final f = labelPageFormat(5000, 2500);
    expect(f.width, closeTo(50 / 25.4 * 72, 0.01));
    expect(f.marginLeft, 0);
  });

  test('verification lock round-trips through the repository', () async {
    await printers.save(printerIn(PrinterLanguage.tspl));
    expect((await printers.get('p1'))!.isVerified, isFalse);
    await printers.markVerified('p1', DateTime(2026, 12, 16, 10));
    final s = (await printers.get('p1'))!;
    expect(s.verifiedAt, DateTime(2026, 12, 16, 10));
    expect(s.info.language, PrinterLanguage.tspl);
    await printers.markVerified('p1', null);
    expect((await printers.get('p1'))!.isVerified, isFalse);
  });

  test('planModeFor forces full raster only for raster-only languages', () {
    expect(planModeFor(printerIn(PrinterLanguage.tspl), PlanMode.auto), PlanMode.auto);
    expect(planModeFor(printerIn(PrinterLanguage.cpcl), PlanMode.auto), PlanMode.fullRaster);
  });
}
