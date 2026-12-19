import 'package:meta/meta.dart';

/// Where a queued job is in its life.
enum QueueJobState {
  /// Waiting for its printer.
  pending,

  /// Chunks are being sent now.
  printing,

  /// Stopped by the user after a whole chunk; [QueueEngine.resume] continues.
  paused,

  /// Every unit was sent.
  done,

  /// A chunk failed; [QueueEngine.retry] continues from the first unsent unit.
  failed,

  /// Stopped for good by the user (or rejected by an approver).
  cancelled,

  /// Held until a supervisor or admin approves it ([QueueEngine.approve]);
  /// never sent before that (ADR 0018).
  awaitingApproval;

  bool get finished => this == done || this == cancelled;
  bool get active => this == pending || this == printing;
}

/// What the user says came out of a chunk in doubt.
enum UncertainAnswer {
  /// Nothing printed: send the whole chunk again.
  nonePrinted,

  /// All of it printed: continue after it.
  allPrinted,

  /// Part of it printed: continue from a unit the user gives.
  someFrom,
}

/// Units whose bytes may or may not have reached the printer: a write broke
/// midway, or the app stopped while the chunk was in flight. The queue never
/// resends them until the user says what came out
/// ([QueueEngine.resolveUncertain]).
@immutable
class UncertainRange {
  const UncertainRange(this.from, this.count, {this.labels = 0});

  /// First unit (0-based, within the job) of the chunk in doubt.
  final int from;
  final int count;

  /// Physical labels the chunk would print.
  final int labels;
  int get end => from + count;

  Map<String, Object?> toJson() => {'from': from, 'count': count, 'labels': labels};
  static UncertainRange? fromJson(Object? j) => j is Map
      ? UncertainRange(
          (j['from'] as num).toInt(),
          (j['count'] as num).toInt(),
          labels: (j['labels'] as num?)?.toInt() ?? 0,
        )
      : null;

  @override
  bool operator ==(Object other) =>
      other is UncertainRange &&
      other.from == from &&
      other.count == count &&
      other.labels == labels;
  @override
  int get hashCode => Object.hash(from, count, labels);
}

/// One job in a printer's queue. A job is [totalUnits] units (data rows, or
/// labels for a plain print), sent in chunks of [chunkUnits]. [sentUnits] only
/// grows after a chunk was fully handed to the printer, so a restart or a
/// retry never resends what already went out.
@immutable
class QueueJob {
  const QueueJob({
    required this.id,
    required this.printerId,
    required this.title,
    required this.totalUnits,
    required this.createdAt,
    this.state = QueueJobState.pending,
    this.sentUnits = 0,
    this.sentLabels = 0,
    this.skippedUnits = 0,
    this.chunkUnits = 50,
    this.uncertain,
    this.error,
    this.spec = const {},
    this.updatedAt,
    this.requestedBy,
    this.approvedBy,
  });

  final String id;
  final String printerId;

  /// What the user sees: design name and data source.
  final String title;
  final int totalUnits;
  final int sentUnits;

  /// Physical labels sent so far (copies included).
  final int sentLabels;

  /// Units that produced no label (invalid row, zero copies).
  final int skippedUnits;
  final int chunkUnits;
  final QueueJobState state;
  final UncertainRange? uncertain;

  /// Last failure, in the transport's words (shown under the Arabic message).
  final String? error;

  /// App data that rebuilds the labels (design id, data source, options).
  /// JSON-safe values only.
  final Map<String, Object?> spec;
  final DateTime createdAt;
  final DateTime? updatedAt;

  /// User who queued the job (roles on), and who approved or rejected it.
  final String? requestedBy, approvedBy;

  int get remainingUnits => totalUnits - sentUnits;
  double get fraction => totalUnits == 0 ? 1 : sentUnits / totalUnits;

  QueueJob copyWith({
    QueueJobState? state,
    int? sentUnits,
    int? sentLabels,
    int? skippedUnits,
    UncertainRange? Function()? uncertain,
    String? Function()? error,
    DateTime? updatedAt,
    String? approvedBy,
  }) => QueueJob(
    id: id,
    printerId: printerId,
    title: title,
    totalUnits: totalUnits,
    createdAt: createdAt,
    chunkUnits: chunkUnits,
    spec: spec,
    state: state ?? this.state,
    sentUnits: sentUnits ?? this.sentUnits,
    sentLabels: sentLabels ?? this.sentLabels,
    skippedUnits: skippedUnits ?? this.skippedUnits,
    uncertain: uncertain == null ? this.uncertain : uncertain(),
    error: error == null ? this.error : error(),
    updatedAt: updatedAt ?? this.updatedAt,
    requestedBy: requestedBy,
    approvedBy: approvedBy ?? this.approvedBy,
  );

  Map<String, Object?> toJson() => {
    'id': id,
    'printerId': printerId,
    'title': title,
    'totalUnits': totalUnits,
    'sentUnits': sentUnits,
    'sentLabels': sentLabels,
    'skippedUnits': skippedUnits,
    'chunkUnits': chunkUnits,
    'state': state.name,
    'uncertain': uncertain?.toJson(),
    'error': error,
    'spec': spec,
    'createdAt': createdAt.toUtc().toIso8601String(),
    'updatedAt': updatedAt?.toUtc().toIso8601String(),
    if (requestedBy != null) 'requestedBy': requestedBy,
    if (approvedBy != null) 'approvedBy': approvedBy,
  };

  static QueueJob fromJson(Map<String, Object?> j) => QueueJob(
    id: j['id']! as String,
    printerId: j['printerId']! as String,
    title: (j['title'] as String?) ?? '',
    totalUnits: (j['totalUnits']! as num).toInt(),
    sentUnits: (j['sentUnits'] as num?)?.toInt() ?? 0,
    sentLabels: (j['sentLabels'] as num?)?.toInt() ?? 0,
    skippedUnits: (j['skippedUnits'] as num?)?.toInt() ?? 0,
    chunkUnits: (j['chunkUnits'] as num?)?.toInt() ?? 50,
    state: QueueJobState.values.asNameMap()[j['state']] ?? QueueJobState.failed,
    uncertain: UncertainRange.fromJson(j['uncertain']),
    error: j['error'] as String?,
    spec: Map<String, Object?>.unmodifiable((j['spec'] as Map?)?.cast<String, Object?>() ?? {}),
    createdAt: DateTime.parse(j['createdAt']! as String),
    updatedAt: j['updatedAt'] == null ? null : DateTime.parse(j['updatedAt']! as String),
    requestedBy: j['requestedBy'] as String?,
    approvedBy: j['approvedBy'] as String?,
  );
}
