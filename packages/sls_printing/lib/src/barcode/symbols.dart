import 'package:barcode/barcode.dart' as bc;
import 'package:qr/qr.dart';
import 'dart:typed_data';

import 'package:sls_core/sls_core.dart';

import 'gs1_128.dart';

/// A linear bar code as alternating bar/space runs measured in modules,
/// starting with a bar. Encoded by the pure-Dart `barcode` package so the
/// editor preview, the bitmap path and the planner all use one encoder.
class LinearSymbol {
  LinearSymbol._(this.runs, this.text, [this.codewords]);

  /// Code 128 codewords (GS1-128 only), from start to stop.
  final List<int>? codewords;

  /// Run lengths in modules: bar, space, bar, …
  final List<int> runs;

  /// Human readable text (with the computed check digit for GTINs).
  final String text;

  int get modules => runs.fold(0, (a, b) => a + b);
}

/// A square 2-D symbol (QR) as dark modules, row-major.
class MatrixSymbol {
  MatrixSymbol._(this.size, this.dark);
  final int size;
  final List<bool> dark;
  bool isDark(int x, int y) => dark[y * size + x];
}

/// Thrown when data cannot be encoded in the requested symbology.
class SymbolEncodingException implements Exception {
  SymbolEncodingException(this.message);
  final String message;
  @override
  String toString() => 'SymbolEncodingException: $message';
}

/// GTIN data with its check digit: EAN-13/EAN-8/UPC-A accept data with or
/// without the check digit (validated by `barcodeDataError`).
String gtinWithCheck(BarcodeSymbology s, String data) {
  final payload = switch (s) {
    BarcodeSymbology.ean13 => 12,
    BarcodeSymbology.ean8 => 7,
    BarcodeSymbology.upca => 11,
    _ => throw ArgumentError('not a GTIN symbology'),
  };
  final base = data.substring(0, payload);
  return '$base${gtinCheckDigit(base)}';
}

bc.Barcode _codec(BarcodeSymbology s) => switch (s) {
  BarcodeSymbology.code128 => bc.Barcode.code128(),
  BarcodeSymbology.code39 => bc.Barcode.code39(),
  BarcodeSymbology.ean13 => bc.Barcode.ean13(),
  BarcodeSymbology.ean8 => bc.Barcode.ean8(),
  BarcodeSymbology.upca => bc.Barcode.upcA(),
  BarcodeSymbology.gs1128 => throw StateError('gs1128 has its own encoder'),
};

/// Encodes [data] as [s]. Validates with sls_core rules first so editor and
/// printer agree on what is valid.
LinearSymbol encodeLinear(BarcodeSymbology s, String data) {
  final err = barcodeDataError(s, data);
  if (err != null) throw SymbolEncodingException('${s.name}: $err');
  if (s == BarcodeSymbology.gs1128) {
    final List<int> cws;
    try {
      cws = Gs1128.codewords(data);
    } on Gs1Exception catch (e) {
      throw SymbolEncodingException('gs1128: ${e.code}');
    }
    final text = Gs1Message.parseBracketed(data).bracketed;
    return LinearSymbol._(List.unmodifiable(Gs1128.runs(cws)), text, List.unmodifiable(cws));
  }
  final isGtin =
      s == BarcodeSymbology.ean13 || s == BarcodeSymbology.ean8 || s == BarcodeSymbology.upca;
  final value = isGtin ? gtinWithCheck(s, data) : data;
  final List<bc.BarcodeElement> elements;
  try {
    elements = _codec(s).make(value, width: 1, height: 1, drawText: false).toList();
  } on bc.BarcodeException catch (e) {
    throw SymbolEncodingException(e.message);
  }
  final bars = elements.whereType<bc.BarcodeBar>().toList();
  // The package lays modules out uniformly over the given width; the
  // narrowest run is exactly one module in every symbology used here.
  final unit = bars.map((b) => b.width).reduce((a, b) => a < b ? a : b);
  final runs = <int>[];
  var expectBlack = true;
  for (final b in bars) {
    final m = (b.width / unit).round();
    if (b.black != expectBlack) {
      if (runs.isEmpty) continue; // leading space: skip
      throw StateError('unexpected run order');
    }
    runs.add(m);
    expectBlack = !expectBlack;
  }
  if (runs.length.isEven) runs.removeLast(); // trailing space
  return LinearSymbol._(List.unmodifiable(runs), value);
}

/// Encodes [data] (UTF-8, byte mode) as a QR code with error correction
/// [ec], using the pure-Dart `qr` package.
MatrixSymbol encodeQr(String data, QrErrorCorrection ec) {
  if (data.isEmpty) throw SymbolEncodingException('qr: empty');
  final level = switch (ec) {
    QrErrorCorrection.l => QrErrorCorrectLevel.L,
    QrErrorCorrection.m => QrErrorCorrectLevel.M,
    QrErrorCorrection.q => QrErrorCorrectLevel.Q,
    QrErrorCorrection.h => QrErrorCorrectLevel.H,
  };
  try {
    final img = QrImage(QrCode.fromData(data: data, errorCorrectLevel: level));
    final n = img.moduleCount;
    return MatrixSymbol._(
      n,
      List.unmodifiable([
        for (var y = 0; y < n; y++)
          for (var x = 0; x < n; x++) img.isDark(y, x),
      ]),
    );
  } on InputTooLongException catch (e) {
    throw SymbolEncodingException('qr: ${e.message}');
  }
}

/// The symbol a [QrElement] draws: QR, or GS1 DataMatrix for
/// [MatrixSymbology.gs1DataMatrix].
MatrixSymbol encodeMatrix(QrElement e) => switch (e.symbology) {
  MatrixSymbology.qr => encodeQr(e.data, e.errorCorrection),
  MatrixSymbology.gs1DataMatrix => encodeGs1DataMatrix(e.data),
};

/// GS1 DataMatrix (ECC 200) for a bracketed element string: FNC1
/// (codeword 232) first and as the separator (GS1 General Specifications
/// R26.0 §7.8.4), ASCII encodation with digit pairs. Built with the
/// Apache-2.0 `barcode` package (`DataMatrixEncoder.fnc1()` / `ascii()`,
/// symbol sizes 10×10 … 144×144, square only).
MatrixSymbol encodeGs1DataMatrix(String bracketed) {
  final Gs1Message msg;
  try {
    msg = Gs1Message.parseBracketed(bracketed);
  } on Gs1Exception catch (e) {
    throw SymbolEncodingException('gs1datamatrix: ${e.code}');
  }
  final enc = bc.DataMatrixEncoder();
  for (final seg in msg.segments) {
    enc
      ..fnc1()
      ..ascii(seg);
  }
  return _matrixFromBytes(enc.toBytes());
}

MatrixSymbol _matrixFromBytes(Uint8List bytes) {
  final List<bc.BarcodeBar> bars;
  try {
    bars = bc.Barcode.dataMatrix()
        .makeBytes(bytes, width: 1, height: 1)
        .whereType<bc.BarcodeBar>()
        .toList();
  } on bc.BarcodeException catch (e) {
    throw SymbolEncodingException('datamatrix: ${e.message}');
  }
  // On a 1×1 box every module is 1/size high; rows are runs of modules.
  final n = (1 / bars.first.height).round();
  final dark = List<bool>.filled(n * n, false);
  for (final b in bars) {
    if (!b.black) continue;
    final y = (b.top * n).round(), x0 = (b.left * n).round(), w = (b.width * n).round();
    for (var x = x0; x < x0 + w; x++) {
      dark[y * n + x] = true;
    }
  }
  return MatrixSymbol._(n, List.unmodifiable(dark));
}

/// Rectangles (x, y, w, h) in dots for a linear symbol drawn with an integer
/// [moduleDots] and bar [heightDots], origin at the symbol's left edge.
/// Integer module widths are what make a printed bar code scannable.
List<(int, int, int, int)> linearBars(LinearSymbol sym, int moduleDots, int heightDots) {
  final out = <(int, int, int, int)>[];
  var x = 0;
  for (var i = 0; i < sym.runs.length; i++) {
    final w = sym.runs[i] * moduleDots;
    if (i.isEven) out.add((x, 0, w, heightDots));
    x += w;
  }
  return out;
}

/// Largest integer module width (dots) that fits [availableDots], or 0.
int fitModuleDots(int modules, int availableDots) => modules <= 0 ? 0 : availableDots ~/ modules;
