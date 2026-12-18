import 'package:meta/meta.dart';

import '../document/elements.dart';
import '../document/label_document.dart';
import '../gs1/gs1_element_string.dart';
import 'barcode_rules.dart';

enum Severity { error, warning }

@immutable
class ValidationIssue {
  const ValidationIssue(this.code, this.path, {this.severity = Severity.error});

  /// Stable machine code, e.g. `element.size.negative`.
  final String code;

  /// Where the problem is, e.g. `elements[3].frame`.
  final String path;
  final Severity severity;

  @override
  String toString() => '${severity.name}:$code@$path';
}

class DocumentValidationException implements Exception {
  DocumentValidationException(this.issues);
  final List<ValidationIssue> issues;
  @override
  String toString() => 'DocumentValidationException(${issues.join(', ')})';
}

/// Hard limits that keep documents sane regardless of printer.
abstract final class Limits {
  static const int minCanvas = 100; // 1 mm
  static const int maxCanvasWidth = 50000; // 500 mm
  static const int maxCanvasHeight = 200000; // 2 m
  static const int maxElements = 2000;
  static const int maxTextLength = 4000;
  static const int maxQrBytes = 2953; // QR v40-L binary capacity
  static const double minFontPt = 2;
  static const double maxFontPt = 400;
  static const int maxStrokeWidth = 2000; // 20 mm
  static const int maxNameLength = 200;

  /// Elements may extend this far outside the canvas (bleed / partial).
  static const int maxOutside = 100000;
}

final RegExp _fieldName = RegExp(r'^\$?[\p{L}_][\p{L}\p{N}_.\-]{0,63}$', unicode: true);
final RegExp _sha256Hex = RegExp(r'^[0-9a-f]{64}$');

/// Validates a [LabelDocument]. Never throws; returns the list of issues.
/// [knownAssets], when provided, must contain every image asset id.
List<ValidationIssue> validateDocument(LabelDocument doc, {Set<String>? knownAssets}) {
  final issues = <ValidationIssue>[];
  void err(String code, String path) => issues.add(ValidationIssue(code, path));
  void warn(String code, String path) =>
      issues.add(ValidationIssue(code, path, severity: Severity.warning));

  if (doc.id.isEmpty) err('doc.id.empty', 'id');
  if (doc.name.trim().isEmpty) err('doc.name.empty', 'name');
  if (doc.name.length > Limits.maxNameLength) err('doc.name.too_long', 'name');
  final c = doc.canvas;
  if (c.width < Limits.minCanvas || c.width > Limits.maxCanvasWidth) {
    err('canvas.width.range', 'canvas.w');
  }
  if (c.height < Limits.minCanvas || c.height > Limits.maxCanvasHeight) {
    err('canvas.height.range', 'canvas.h');
  }
  if (c.cornerRadius < 0) err('canvas.radius.negative', 'canvas.radius');
  if (doc.elements.length > Limits.maxElements) {
    err('doc.elements.too_many', 'elements');
  }

  final groupIds = <String>{};
  for (var i = 0; i < doc.groups.length; i++) {
    final g = doc.groups[i];
    if (g.id.isEmpty || !groupIds.add(g.id)) {
      err('group.id.invalid', 'groups[$i]');
    }
  }

  final ids = <String>{};
  final usedGroups = <String>{};
  for (var i = 0; i < doc.elements.length; i++) {
    final e = doc.elements[i];
    final p = 'elements[$i]';
    if (e.id.isEmpty || !ids.add(e.id)) err('element.id.invalid', '$p.id');
    final f = e.frame;
    if (f.width < 0 || f.height < 0) err('element.size.negative', '$p.frame');
    final zeroOk = e is LineElement;
    if (!zeroOk && (f.width == 0 || f.height == 0)) {
      err('element.size.zero', '$p.frame');
    }
    if (zeroOk && f.width == 0 && f.height == 0) {
      err('element.size.zero', '$p.frame');
    }
    if (!f.rotation.isFinite || f.rotation < 0 || f.rotation >= 360) {
      err('element.rotation.range', '$p.frame.rot');
    }
    if (f.right < -Limits.maxOutside ||
        f.bottom < -Limits.maxOutside ||
        f.left > c.width + Limits.maxOutside ||
        f.top > c.height + Limits.maxOutside) {
      err('element.position.range', '$p.frame');
    } else if (f.right <= 0 || f.bottom <= 0 || f.left >= c.width || f.top >= c.height) {
      warn('element.outside_canvas', '$p.frame');
    }
    final s = e.style;
    if (s.strokeWidth < 0 || s.strokeWidth > Limits.maxStrokeWidth) {
      err('style.stroke.range', '$p.style');
    }
    if (!s.fontSizePt.isFinite ||
        s.fontSizePt < Limits.minFontPt ||
        s.fontSizePt > Limits.maxFontPt) {
      err('style.font.range', '$p.style');
    }
    if (e.groupId != null) {
      if (!groupIds.contains(e.groupId)) {
        err('element.group.unknown', '$p.groupId');
      }
      usedGroups.add(e.groupId!);
    }
    final b = e.binding;
    if (b != null && !_fieldName.hasMatch(b.field)) {
      err('binding.field.invalid', '$p.binding');
    }
    if (b?.format != null && b!.format!.length > 200) {
      err('binding.format.too_long', '$p.binding');
    }
    _validateKind(e, p, err, knownAssets);
  }
  for (final g in groupIds.difference(usedGroups)) {
    warn('group.empty', 'groups[$g]');
  }
  return issues;
}

void _validateKind(
  LabelElement e,
  String p,
  void Function(String, String) err,
  Set<String>? knownAssets,
) {
  switch (e) {
    case TextElement(:final text, :final maxLines):
      if (text.length > Limits.maxTextLength) err('text.too_long', '$p.text');
      if (maxLines != null && (maxLines < 1 || maxLines > 100)) {
        err('text.max_lines.range', '$p.maxLines');
      }
    case ImageElement(:final assetId):
      if (!_sha256Hex.hasMatch(assetId)) {
        err('image.asset.invalid', '$p.asset');
      } else if (knownAssets != null && !knownAssets.contains(assetId)) {
        err('image.asset.missing', '$p.asset');
      }
    case BarcodeElement(:final symbology, :final data):
      // A bound barcode may carry an empty sample value.
      if (!(e.binding != null && data.isEmpty) && !data.contains('{{')) {
        final r = barcodeDataError(symbology, data);
        if (r != null) err('barcode.data.$r', '$p.data');
      }
    case QrElement(:final data, :final symbology):
      if (data.isEmpty && e.binding == null) err('qr.data.empty', '$p.data');
      if (symbology == MatrixSymbology.gs1DataMatrix &&
          data.isNotEmpty &&
          e.binding == null &&
          !data.contains('{{')) {
        final r = gs1DataError(data);
        if (r != null) err('qr.gs1.$r', '$p.data');
      }
      if (_utf8Length(data) > Limits.maxQrBytes) {
        err('qr.data.too_long', '$p.data');
      }
    case RectElement(:final cornerRadius):
      if (cornerRadius < 0) err('rect.radius.negative', '$p.radius');
    case EllipseElement():
    case LineElement():
      break;
  }
}

int _utf8Length(String s) {
  var n = 0;
  for (final r in s.runes) {
    n += r < 0x80
        ? 1
        : r < 0x800
        ? 2
        : r < 0x10000
        ? 3
        : 4;
  }
  return n;
}

/// Throws [DocumentValidationException] when [doc] has any error-level issue.
void ensureValid(LabelDocument doc, {Set<String>? knownAssets}) {
  final errors = validateDocument(
    doc,
    knownAssets: knownAssets,
  ).where((i) => i.severity == Severity.error).toList();
  if (errors.isNotEmpty) throw DocumentValidationException(errors);
}
