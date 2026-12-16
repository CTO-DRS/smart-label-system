import 'package:meta/meta.dart';
import 'package:sls_core/sls_core.dart';

/// How much a suggestion matters.
enum AdviceLevel { info, warning, error }

/// One finding of the offline design advisor. [code] is stable (tests, UI
/// filters); [params] fill the bilingual message from `adviceMessage`.
@immutable
class Suggestion {
  const Suggestion(this.code, this.level, {this.elementId, this.params = const {}, this.fix});

  final String code;
  final AdviceLevel level;
  final String? elementId;
  final Map<String, Object> params;

  /// Pure auto-fix, or `null` when the user must decide.
  final LabelDocument Function(LabelDocument doc)? fix;

  bool get fixable => fix != null;

  @override
  String toString() => '${level.name}:$code${elementId == null ? '' : '@$elementId'} $params';
}

/// 1 pt in hmm (0.01 mm): 25.4 mm / 72.
const double hmmPerPt = 2540 / 72;

/// Whether [s] contains Arabic-script characters.
bool hasArabic(String s) => s.runes.any(
  (r) =>
      (r >= 0x0600 && r <= 0x06FF) ||
      (r >= 0x0750 && r <= 0x077F) ||
      (r >= 0x08A0 && r <= 0x08FF) ||
      (r >= 0xFB50 && r <= 0xFDFF) ||
      (r >= 0xFE70 && r <= 0xFEFF),
);

/// Replaces one element of [doc].
LabelDocument replaceElement(LabelDocument doc, String id, LabelElement Function(LabelElement) f) =>
    doc.mapElements([id], f);
