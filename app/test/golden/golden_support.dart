import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

/// Loads the bundled IBM Plex Sans Arabic and Material Icons into the test
/// engine so goldens and screenshots show real glyphs instead of boxes.
Future<void> loadAppFonts() async {
  Future<ByteData> asset(String key) => rootBundle.load(key);
  final plex = FontLoader('IBMPlexSansArabic');
  for (final w in ['Regular', 'Medium', 'SemiBold', 'Bold']) {
    plex.addFont(asset('assets/fonts/IBMPlexSansArabic-$w.ttf'));
  }
  await plex.load();
  final icons = FontLoader('MaterialIcons')..addFont(asset('fonts/MaterialIcons-Regular.otf'));
  await icons.load();
}

/// Golden comparator that accepts up to [tolerance] (0–1) of differing
/// pixels, so anti-aliasing differences between machines (local Linux vs
/// the CI runner) do not fail the build while layout regressions still do.
class TolerantGoldenComparator extends LocalFileComparator {
  TolerantGoldenComparator(super.testFile, {this.tolerance = 0.02});
  final double tolerance;

  @override
  Future<bool> compare(Uint8List imageBytes, Uri golden) async {
    final result = await GoldenFileComparator.compareLists(
      imageBytes,
      await getGoldenBytes(golden),
    );
    if (result.passed || result.diffPercent <= tolerance) {
      result.dispose();
      return true;
    }
    final error = await generateFailureOutput(result, golden, basedir);
    result.dispose();
    throw FlutterError(error);
  }
}
