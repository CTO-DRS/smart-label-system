import 'dart:io';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'package:image_picker/image_picker.dart';
import 'package:mobile_scanner/mobile_scanner.dart' as ms;
import 'package:sls_assistant/sls_assistant.dart';

/// Reads text (and bar codes) from a photo. Android only: Google ML Kit
/// text recognition v2 with the bundled **Latin** model (on-device, free,
/// no network, no key). ML Kit has no Arabic model, so Arabic text is read
/// by the Tesseract reader instead when its pack is installed (ADR 0013,
/// 0015). Windows: [available] is false and the feature is hidden.
abstract class PhotoTextReader {
  bool get available;

  /// A photo path from the camera or the gallery, or null if cancelled.
  Future<String?> pick({required bool camera});

  Future<OcrScan> read(String path);
}

class MlKitPhotoTextReader implements PhotoTextReader {
  @override
  bool get available => Platform.isAndroid;

  @override
  Future<String?> pick({required bool camera}) async {
    final f = await ImagePicker().pickImage(
      source: camera ? ImageSource.camera : ImageSource.gallery,
      maxWidth: 2400,
      maxHeight: 2400,
      imageQuality: 92,
    );
    return f?.path;
  }

  @override
  Future<OcrScan> read(String path) async {
    final bytes = await File(path).readAsBytes();
    final buffer = await ui.ImmutableBuffer.fromUint8List(bytes);
    final desc = await ui.ImageDescriptor.encoded(buffer);
    final w = desc.width.toDouble(), h = desc.height.toDouble();
    desc.dispose();
    buffer.dispose();
    final recognizer = TextRecognizer(script: TextRecognitionScript.latin);
    final List<OcrTextBlock> blocks;
    try {
      final text = await recognizer.processImage(InputImage.fromFilePath(path));
      blocks = [for (final b in text.blocks) _block(b)];
    } finally {
      await recognizer.close();
    }
    return OcrScan(imageWidth: w, imageHeight: h, blocks: blocks, codes: await readCodes(path));
  }

  static OcrTextBlock _block(TextBlock b) {
    final lines = b.lines.isEmpty ? 1 : b.lines.length;
    final lh = b.lines.isEmpty
        ? b.boundingBox.height
        : b.lines.map((l) => l.boundingBox.height).reduce((a, c) => a + c) / lines;
    return OcrTextBlock(
      b.lines.isEmpty ? b.text : b.lines.map((l) => l.text).join('\n'),
      _rect(b.boundingBox),
      lineHeight: lh,
      lines: lines,
    );
  }

  static OcrRect _rect(Rect r) => OcrRect(r.left, r.top, r.width, r.height);

  /// Bar codes in the same photo (mobile_scanner's bundled ML Kit model).
  /// Any failure just means no codes.
  static Future<List<OcrCode>> readCodes(String path) async {
    final c = ms.MobileScannerController(autoStart: false);
    try {
      final cap = await c.analyzeImage(path);
      return [
        for (final b in cap?.barcodes ?? const <ms.Barcode>[])
          if ((b.rawValue ?? '').isNotEmpty && b.corners.isNotEmpty)
            OcrCode(b.rawValue!, _format(b.format), _bounds(b.corners)),
      ];
    } on Object {
      return const [];
    } finally {
      await c.dispose();
    }
  }

  static OcrRect _bounds(List<Offset> pts) {
    final xs = pts.map((p) => p.dx), ys = pts.map((p) => p.dy);
    final l = xs.reduce(math.min), t = ys.reduce(math.min);
    return OcrRect(l, t, xs.reduce(math.max) - l, ys.reduce(math.max) - t);
  }

  static OcrCodeFormat _format(ms.BarcodeFormat f) => switch (f) {
    ms.BarcodeFormat.ean13 => OcrCodeFormat.ean13,
    ms.BarcodeFormat.ean8 => OcrCodeFormat.ean8,
    ms.BarcodeFormat.upcA => OcrCodeFormat.upca,
    ms.BarcodeFormat.code128 => OcrCodeFormat.code128,
    ms.BarcodeFormat.code39 => OcrCodeFormat.code39,
    ms.BarcodeFormat.qrCode => OcrCodeFormat.qr,
    _ => OcrCodeFormat.other,
  };
}

/// Overridden in tests and screenshots with a fake.
final photoTextReaderProvider = Provider<PhotoTextReader>((ref) => MlKitPhotoTextReader());
