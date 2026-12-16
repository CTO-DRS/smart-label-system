import 'package:meta/meta.dart';

import '../raster/mono_bitmap.dart';

/// One rendered label for the operating system's print path, with its
/// physical size so the driver page can be set to the label.
@immutable
class SystemPrintPage {
  const SystemPrintPage({
    required this.bitmap,
    required this.widthHmm,
    required this.heightHmm,
    required this.dpi,
    this.copies = 1,
  });

  /// The whole label, 1 bit per dot, rendered at [dpi].
  final MonoBitmap bitmap;
  final int widthHmm, heightHmm, dpi, copies;
}

/// "System driver" output: prints rendered labels through whatever driver
/// the OS has for the printer (Windows GDI, Android print framework). The
/// universal fallback for printers whose command language the app does not
/// speak. Implementations live in the platform packages / app.
abstract interface class SystemLabelPrinter {
  String get describe;

  /// Prints [pages] as one document, one page per label copy.
  Future<void> printPages(List<SystemPrintPage> pages, {String jobName = 'Smart Label'});
}
