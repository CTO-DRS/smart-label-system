import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sls_core/sls_core.dart';
import 'package:sls_lan/sls_lan.dart';
import 'package:sls_layout/sls_layout.dart';
import 'package:sls_printing/sls_printing.dart';

import '../../../app/providers.dart';
import '../../../data/repositories/settings_repository.dart';
import '../../printing/application/flutter_rasterizer.dart';

/// Makes the client for a host (tests override it with a fake).
final lanClientFactoryProvider = Provider<LanClient Function(String host, int port)>(
  (ref) =>
      (host, port) => LanClient(host, port),
);

/// Renders a label for a host printer (tests override it).
final lanRendererProvider = Provider<LanRenderer>((ref) {
  return (doc, printer) async {
    final merged = MergeEngine.merge(doc, const {}).document;
    final r = FlutterLabelRasterizer(
      images: await decodeAssets(ref.read(assetRepositoryProvider), merged),
    );
    return r.rasterize(merged, dpi: printer.dpi);
  };
});

typedef LanRenderer = Future<MonoBitmap> Function(LabelDocument doc, LanPrinter printer);

/// Builds the job: the label rendered on the phone at the host printer's
/// resolution, so Arabic shaping and images come out exactly as previewed.
/// Throws `too_wide` when the label is wider than that printer's head.
Future<LanJob> buildLanJob(
  LabelDocument doc,
  LanPrinter printer,
  int copies,
  LanRenderer render,
) async {
  if (hmmToDots(doc.canvas.width, printer.dpi) > printer.maxWidthDots) {
    throw const LanException('too_wide');
  }
  final bmp = await render(doc, printer);
  return LanJob(
    printerId: printer.id,
    copies: copies,
    dpi: printer.dpi,
    widthHmm: doc.canvas.width,
    heightHmm: doc.canvas.height,
    widthDots: bmp.width,
    heightDots: bmp.height,
    bits: bmp.bits,
    name: doc.name,
  );
}

/// The last host this phone paired with, so the next print needs no PIN.
class SavedLanHost {
  const SavedLanHost(this.host, this.port, this.token, this.name);
  final String host;
  final int port;
  final String token;
  final String name;

  static const key = 'lan.client_host';

  static Future<SavedLanHost?> load(SettingsRepository repo) async {
    final v = await repo.read(key);
    if (v is! Map) return null;
    final h = v['host'], p = v['port'], t = v['token'], n = v['name'];
    if (h is! String || p is! int || t is! String) return null;
    return SavedLanHost(h, p, t, n is String ? n : h);
  }

  Future<void> save(SettingsRepository repo) =>
      repo.write(key, {'host': host, 'port': port, 'token': token, 'name': name});

  static Future<void> clear(SettingsRepository repo) => repo.write(key, null);
}
