import 'dart:async';

import 'package:flutter_test/flutter_test.dart';

import 'golden_support.dart';

/// Applies to tests in test/golden/: real fonts + tolerant comparator.
Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  TestWidgetsFlutterBinding.ensureInitialized();
  await loadAppFonts();
  final base = goldenFileComparator;
  if (base is LocalFileComparator) {
    goldenFileComparator = TolerantGoldenComparator(Uri.parse('${base.basedir}golden_test.dart'));
  }
  await testMain();
}
