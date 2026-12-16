import 'package:meta/meta.dart';
import 'package:sls_core/sls_core.dart';

enum IntentAction { create, print, import, review, unknown }

enum ContentKind { name, nameEn, price, barcode, qr, expiry, production, serial, sku, unit, today }

enum DataSourceKind { xlsx, csv, json, anyFile }

/// What the user asked for, as understood offline. Every field is optional;
/// [unknownWords] keeps what was not understood so the UI can say so.
@immutable
class AssistantIntent {
  const AssistantIntent({
    this.actions = const {},
    this.widthMm,
    this.heightMm,
    this.count,
    this.copies,
    this.copiesFromQuantity = false,
    this.contents = const {},
    this.symbology,
    this.source,
    this.currency,
    this.hijri = false,
    this.unknownWords = const [],
  });

  final Set<IntentAction> actions;
  final double? widthMm, heightMm;

  /// Labels/records requested ("100 ملصق").
  final int? count;

  /// Copies per record ("نسختين").
  final int? copies;

  /// "حسب الكمية": copies come from each record's quantity column.
  final bool copiesFromQuantity;
  final Set<ContentKind> contents;
  final BarcodeSymbology? symbology;
  final DataSourceKind? source;
  final String? currency;
  final bool hijri;
  final List<String> unknownWords;

  bool get hasSize => widthMm != null && heightMm != null;
  bool get isEmpty => actions.isEmpty && contents.isEmpty && !hasSize && count == null;

  /// 0–1: share of words that were understood.
  double confidence(int totalWords) => totalWords == 0 ? 0 : 1 - unknownWords.length / totalWords;
}
