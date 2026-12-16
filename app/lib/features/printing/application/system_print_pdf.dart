import 'dart:typed_data';

import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:sls_printing/sls_printing.dart';

/// The label pages as a PDF whose page size is the label size, each page
/// filled edge to edge by the 1-bit label image (one page per copy).
Future<Uint8List> buildLabelPdf(List<SystemPrintPage> pages, {String title = 'Smart Label'}) {
  if (pages.isEmpty) throw ArgumentError('no pages');
  final doc = pw.Document(title: title, creator: 'Smart Label System');
  for (final p in pages) {
    final image = pw.RawImage(
      bytes: _rgba(p.bitmap),
      width: p.bitmap.width,
      height: p.bitmap.height,
    );
    final format = labelPageFormat(p.widthHmm, p.heightHmm);
    for (var c = 0; c < p.copies; c++) {
      doc.addPage(
        pw.Page(
          pageFormat: format,
          build: (_) => pw.SizedBox.expand(child: pw.Image(image, fit: pw.BoxFit.fill)),
        ),
      );
    }
  }
  return doc.save();
}

/// PDF page format of a label in hundredths of a millimetre, no margins.
PdfPageFormat labelPageFormat(int widthHmm, int heightHmm) => PdfPageFormat(
  widthHmm / 100 * PdfPageFormat.mm,
  heightHmm / 100 * PdfPageFormat.mm,
  marginAll: 0,
);

Uint8List _rgba(MonoBitmap b) {
  final out = Uint8List(b.width * b.height * 4);
  var i = 0;
  for (var y = 0; y < b.height; y++) {
    for (var x = 0; x < b.width; x++) {
      final v = b.getPixel(x, y) ? 0 : 255;
      out
        ..[i] = v
        ..[i + 1] = v
        ..[i + 2] = v
        ..[i + 3] = 255;
      i += 4;
    }
  }
  return out;
}

/// System-driver output on Android: the Android print framework through the
/// `printing` package (Printing.layoutPdf), with the PDF at the label size.
/// The system print dialog lets the user pick the printer; a printer appears
/// there only when a print service (e.g. the vendor's plugin or Mopria)
/// supports it. NOT verified on hardware.
class AndroidSystemPrinter implements SystemLabelPrinter {
  const AndroidSystemPrinter();

  @override
  String get describe => 'android-print://';

  @override
  Future<void> printPages(List<SystemPrintPage> pages, {String jobName = 'Smart Label'}) async {
    final pdf = await buildLabelPdf(pages, title: jobName);
    final ok = await Printing.layoutPdf(
      name: jobName,
      format: labelPageFormat(pages.first.widthHmm, pages.first.heightHmm),
      onLayout: (_) async => pdf,
    );
    if (!ok) throw TransportException('print cancelled');
  }
}
