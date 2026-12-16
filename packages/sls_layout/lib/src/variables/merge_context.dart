import 'package:meta/meta.dart';

/// Where one label sits in a batch, plus the clock used for dates.
///
/// System fields (names start with `$`) are computed from it and can be used
/// in bindings and `{{…}}` placeholders like any data column:
/// - `$record` — 1-based record number in the batch
/// - `$copy` — 1-based copy number of the current record
/// - `$seq` — 1-based label number over the whole batch (records × copies)
/// - `$count` — number of records in the batch
/// - `$today` — `yyyy-MM-dd` of [now]
/// - `$now` — `yyyy-MM-ddTHH:mm:ss` of [now] (local wall time, no zone)
@immutable
class MergeContext {
  const MergeContext({
    this.recordIndex = 0,
    this.copyIndex = 0,
    this.sequence = 0,
    this.recordCount = 1,
    required this.now,
  });

  /// 0-based.
  final int recordIndex;

  /// 0-based.
  final int copyIndex;

  /// 0-based label index over the whole batch.
  final int sequence;
  final int recordCount;
  final DateTime now;

  static const systemFieldNames = ['\$record', '\$copy', '\$seq', '\$count', '\$today', '\$now'];

  Map<String, Object?> get systemFields => {
    '\$record': recordIndex + 1,
    '\$copy': copyIndex + 1,
    '\$seq': sequence + 1,
    '\$count': recordCount,
    '\$today': isoDate(now),
    '\$now': '${isoDate(now)}T${_two(now.hour)}:${_two(now.minute)}:${_two(now.second)}',
  };

  static bool isSystemField(String name) => name.startsWith('\$');
}

String _two(int v) => v.toString().padLeft(2, '0');

/// `yyyy-MM-dd`.
String isoDate(DateTime d) => '${d.year.toString().padLeft(4, '0')}-${_two(d.month)}-${_two(d.day)}';
