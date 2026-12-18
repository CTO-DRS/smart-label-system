import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';
import 'package:sls_assistant/sls_assistant.dart';
import 'package:sls_ocr_android/sls_ocr_android.dart';

import '../../app/providers.dart';
import 'photo_text_reader.dart';

/// Which OCR engine reads the photo. `auto`: Tesseract (Arabic + English)
/// when the Arabic pack is installed, otherwise ML Kit Latin (ADR 0015).
enum OcrEngineChoice { auto, mlkit, tesseract }

enum OcrEngine { mlkit, tesseract }

const ocrEngineKey = 'ocr.engine';

/// The engine that will run for [choice]. Tesseract needs Android and the
/// installed pack; otherwise ML Kit (the fast Latin path) runs.
OcrEngine resolveOcrEngine(
  OcrEngineChoice choice, {
  required bool packInstalled,
  required bool supported,
}) {
  final canTesseract = supported && packInstalled;
  return switch (choice) {
    OcrEngineChoice.mlkit => OcrEngine.mlkit,
    OcrEngineChoice.auto ||
    OcrEngineChoice.tesseract => canTesseract ? OcrEngine.tesseract : OcrEngine.mlkit,
  };
}

/// Tesseract runs on Android only (no free, maintained Windows build we
/// can ship; ADR 0015). Overridden in tests.
final tesseractSupportedProvider = Provider<bool>((ref) => Platform.isAndroid);

/// Pack manager under the app-support directory (`<support>/ocr/tessdata`).
final ocrPackManagerProvider = FutureProvider<OcrPackManager>((ref) async {
  final dir = await getApplicationSupportDirectory();
  return OcrPackManager(root: Directory('${dir.path}/ocr'), http: IoPackHttp());
});

/// Installed state of the Arabic pack (notInstalled when unsupported).
final ocrPackStateProvider = FutureProvider<OcrPackState>((ref) async {
  if (!ref.watch(tesseractSupportedProvider)) return OcrPackState.notInstalled;
  return (await ref.watch(ocrPackManagerProvider.future)).state();
});

/// The user's saved choice (default auto).
final ocrEngineChoiceProvider = FutureProvider<OcrEngineChoice>((ref) async {
  final v = await ref.read(settingsRepositoryProvider).read(ocrEngineKey);
  return OcrEngineChoice.values.where((c) => c.name == v).firstOrNull ?? OcrEngineChoice.auto;
});

Future<void> saveOcrEngineChoice(WidgetRef ref, OcrEngineChoice c) async {
  await ref.read(settingsRepositoryProvider).write(ocrEngineKey, c.name);
  ref.invalidate(ocrEngineChoiceProvider);
}

/// Reads Arabic + English with Tesseract; bar codes still come from the
/// bundled bar code model (same as the ML Kit path).
class TesseractPhotoTextReader implements PhotoTextReader {
  TesseractPhotoTextReader(
    this.dataPath, {
    this.ocr = const TesseractOcr(),
    this.languages = 'ara+eng',
  });
  final String dataPath, languages;
  final TesseractOcr ocr;

  @override
  bool get available => Platform.isAndroid;

  @override
  Future<String?> pick({required bool camera}) => MlKitPhotoTextReader().pick(camera: camera);

  @override
  Future<OcrScan> read(String path) async => ocr.recognize(
    path,
    dataPath: dataPath,
    languages: languages,
    codes: await MlKitPhotoTextReader.readCodes(path),
  );
}

/// The Tesseract reader for the installed pack. Overridden in tests.
final tesseractReaderProvider = FutureProvider<PhotoTextReader>((ref) async {
  final m = await ref.watch(ocrPackManagerProvider.future);
  return TesseractPhotoTextReader(m.dataPath, languages: m.pack.languages);
});
