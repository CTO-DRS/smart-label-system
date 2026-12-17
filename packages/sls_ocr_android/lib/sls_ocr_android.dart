/// Offline Arabic + English OCR on Android through Tesseract (Kotlin plugin
/// over Tesseract4Android 4.9.0, Apache-2.0). The language data is not in
/// the APK: the app downloads it with `OcrPackManager` (sls_assistant).
library;

import 'package:flutter/services.dart';
import 'package:sls_assistant/sls_assistant.dart';

/// The plugin's method channel (`recognize`, `version`).
const slsOcrChannel = MethodChannel('sls_ocr_android');

/// A failure reported by the Kotlin side: `no_data` (language file
/// missing), `image` (cannot decode), `init`, `failed`.
class TesseractException implements Exception {
  TesseractException(this.code, this.message);
  final String code;
  final String? message;
  @override
  String toString() => 'TesseractException($code): $message';
}

/// Calls Tesseract on a photo and returns its text blocks (with the lowest
/// line confidence of each block) in the coordinates of the image
/// Tesseract saw (EXIF rotation applied, longer side ≤ [maxSide]).
class TesseractOcr {
  const TesseractOcr({this.channel = slsOcrChannel, this.maxSide = 2400});
  final MethodChannel channel;
  final int maxSide;

  Future<OcrScan> recognize(
    String path, {
    required String dataPath,
    String languages = 'ara+eng',
    List<OcrCode> codes = const [],
  }) async {
    final Map<Object?, Object?>? r;
    try {
      r = await channel.invokeMapMethod<Object?, Object?>('recognize', {
        'path': path,
        'dataPath': dataPath,
        'languages': languages,
        'maxSide': maxSide,
      });
    } on PlatformException catch (e) {
      throw TesseractException(e.code, e.message);
    }
    if (r == null) throw TesseractException('failed', 'no result');
    final lines = [
      for (final m in (r['lines'] as List? ?? const []).cast<Map<Object?, Object?>>())
        OcrLine.fromMap(m),
    ];
    return OcrScan(
      imageWidth: (r['width'] as num).toDouble(),
      imageHeight: (r['height'] as num).toDouble(),
      blocks: blocksFromLines(lines),
      codes: codes,
    );
  }

  Future<String?> version() => channel.invokeMethod<String>('version');
}
