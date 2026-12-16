/// A migration step upgrading raw JSON from one schema id to the next.
typedef MigrationStep = Map<String, Object?> Function(Map<String, Object?>);

/// Upgrades raw document JSON to the current schema before parsing.
///
/// Each entry maps a *source* schema id to a step that returns JSON tagged
/// with the next schema id. Steps are applied until the JSON reaches
/// [target] or no step matches. Loops are detected and rejected.
///
/// Phase 1 ships with `sls.label/v1` only, so [standard] has no steps; the
/// hook exists so future v2 changes add a single `'sls.label/v1': v1ToV2`
/// entry instead of touching the codec.
class SchemaMigrator {
  const SchemaMigrator({required this.target, this.steps = const {}});

  static const SchemaMigrator standard = SchemaMigrator(target: 'sls.label/v1');

  final String target;
  final Map<String, MigrationStep> steps;

  Map<String, Object?> migrate(Map<String, Object?> json) {
    var current = json;
    final seen = <String>{};
    while (true) {
      final schema = current['schema'];
      if (schema is! String) {
        throw const FormatException(r'$.schema: missing schema id');
      }
      if (schema == target) return current;
      final step = steps[schema];
      if (step == null) {
        throw FormatException('unsupported schema "$schema"');
      }
      if (!seen.add(schema)) {
        throw FormatException('migration loop at "$schema"');
      }
      current = step(Map<String, Object?>.of(current));
    }
  }
}
