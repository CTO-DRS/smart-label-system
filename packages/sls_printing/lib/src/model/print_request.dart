import 'package:meta/meta.dart';
import 'package:sls_core/sls_core.dart';

import 'printer_profile.dart';

/// Which rendering path a job used (decided by the Phase 2 planner).
enum PrintPath { native, hybrid, raster }

/// What the UI asks the printing engine to do. The UI never deals with
/// printer languages; it only builds a [PrintRequest].
@immutable
class PrintRequest {
  PrintRequest({
    required this.document,
    required this.printer,
    required this.profile,
    List<Map<String, Object?>> records = const [],
    this.copies = 1,
  }) : records = List.unmodifiable(records) {
    if (copies < 1 || copies > 10000) {
      throw RangeError.range(copies, 1, 10000, 'copies');
    }
    if (profile.printerId != printer.id) {
      throw ArgumentError('profile/printer mismatch');
    }
  }

  final LabelDocument document;
  final PrinterInfo printer;
  final PrinterProfile profile;

  /// Data records for variable data; empty = print the document as-is.
  final List<Map<String, Object?>> records;
  final int copies;

  int get labelCount => (records.isEmpty ? 1 : records.length) * copies;

  /// Problems that make this request unprintable on [printer] before any
  /// encoding happens (e.g. label wider than the print head).
  List<String> preflight() => [
    if (document.canvas.width > printer.maxWidthHmm) 'label.too_wide',
    if (document.canvas.width > profile.widthHmm + 50) 'label.wider_than_media',
    ...validateDocument(
      document,
    ).where((i) => i.severity == Severity.error).map((i) => 'document.${i.code}'),
  ];
}

enum PrintStatus { queued, sending, done, failed, cancelled }

@immutable
class PrintResult {
  const PrintResult({
    required this.status,
    this.path,
    this.payloadSha256,
    this.bytesSent = 0,
    this.error,
  });

  final PrintStatus status;
  final PrintPath? path;
  final String? payloadSha256;
  final int bytesSent;
  final String? error;

  bool get ok => status == PrintStatus.done;
}
