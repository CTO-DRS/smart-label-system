import 'package:meta/meta.dart';

/// What the guidance system remembers per user (persisted by the app as
/// JSON in its settings table): dismissed tips, mastery counts, whether
/// the first-run tour was seen and the beginner/expert mode.
@immutable
class GuidanceMemory {
  const GuidanceMemory({
    this.dismissed = const {},
    this.mastery = const {},
    this.tourSeen = false,
    this.expert = false,
  });

  factory GuidanceMemory.fromJson(Map<String, Object?> j) => GuidanceMemory(
    dismissed: {for (final d in (j['dismissed'] as List? ?? const [])) '$d'},
    mastery: {
      for (final e in ((j['mastery'] as Map?)?.cast<String, Object?>() ?? const {}).entries)
        e.key: (e.value as num?)?.toInt() ?? 0,
    },
    tourSeen: (j['tourSeen'] as bool?) ?? false,
    expert: (j['expert'] as bool?) ?? false,
  );

  final Set<String> dismissed;

  /// How many times the user did a thing themselves (`print`, `batch`,
  /// `template`, …). Tips teaching it fade once the count is reached.
  final Map<String, int> mastery;
  final bool tourSeen;

  /// Expert mode hides beginner tips; warnings still show.
  final bool expert;

  int masteryOf(String key) => mastery[key] ?? 0;
  bool isDismissed(String id) => dismissed.contains(id);

  GuidanceMemory dismiss(String id) => _copy(dismissed: {...dismissed, id});

  GuidanceMemory recordMastery(String key, [int by = 1]) =>
      _copy(mastery: {...mastery, key: masteryOf(key) + by});

  GuidanceMemory markTourSeen() => _copy(tourSeen: true);
  GuidanceMemory withExpert(bool v) => _copy(expert: v);

  /// «إعادة ضبط التلميحات»: tips, mastery and tour come back; the mode stays.
  GuidanceMemory resetTips() => GuidanceMemory(expert: expert);

  Map<String, Object?> toJson() => {
    'dismissed': dismissed.toList()..sort(),
    'mastery': mastery,
    'tourSeen': tourSeen,
    'expert': expert,
  };

  GuidanceMemory _copy({
    Set<String>? dismissed,
    Map<String, int>? mastery,
    bool? tourSeen,
    bool? expert,
  }) => GuidanceMemory(
    dismissed: Set.unmodifiable(dismissed ?? this.dismissed),
    mastery: Map.unmodifiable(mastery ?? this.mastery),
    tourSeen: tourSeen ?? this.tourSeen,
    expert: expert ?? this.expert,
  );
}
