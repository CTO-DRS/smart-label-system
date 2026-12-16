import 'package:sls_core/sls_core.dart';
import 'package:sls_layout/sls_layout.dart';

enum NewElementKind { text, barcode, qr, rect, ellipse, line }

/// Creates new elements with sensible defaults, centred on the canvas and
/// scaled to its size.
class ElementFactory {
  ElementFactory(this.ids);
  final IdGenerator ids;

  LabelElement create(NewElementKind kind, LabelCanvas canvas, {String sampleText = 'Text'}) {
    final w = canvas.width, h = canvas.height;
    Frame centered(int fw, int fh) =>
        Frame(x: (w - fw) ~/ 2, y: (h - fh) ~/ 2, width: fw, height: fh);
    final short = w < h ? w : h;
    final id = ids.next('el');
    switch (kind) {
      case NewElementKind.text:
        final fh = (h * 0.2).round().clamp(300, 1500);
        return TextElement(
          ElementCommon(
            id: id,
            frame: centered((w * 0.6).round(), fh),
            style: ElementStyle(fontSizePt: RelativeLayout.fontFor(fh)),
          ),
          text: sampleText,
          maxLines: 1,
        );
      case NewElementKind.barcode:
        return BarcodeElement(
          ElementCommon(
            id: id,
            frame: centered((w * 0.7).round(), (h * 0.35).round().clamp(500, 3000)),
          ),
          symbology: BarcodeSymbology.code128,
          data: 'SLS-0001',
        );
      case NewElementKind.qr:
        final s = (short * 0.5).round();
        return QrElement(
          ElementCommon(id: id, frame: centered(s, s)),
          data: 'https://example.com',
        );
      case NewElementKind.rect:
        return RectElement(
          ElementCommon(id: id, frame: centered((w * 0.5).round(), (h * 0.4).round())),
        );
      case NewElementKind.ellipse:
        final s = (short * 0.4).round();
        return EllipseElement(ElementCommon(id: id, frame: centered(s, s)));
      case NewElementKind.line:
        return LineElement(ElementCommon(id: id, frame: centered((w * 0.6).round(), 0)));
    }
  }
}
