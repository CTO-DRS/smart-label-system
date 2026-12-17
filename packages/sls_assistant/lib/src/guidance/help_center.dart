import 'package:meta/meta.dart';

import '../arabic_normalizer.dart';
import '../wizard/question_graph.dart' show LocalText;

@immutable
class HelpArticle {
  const HelpArticle(this.id, this.title, this.body, {this.tags = const [], this.screen});
  factory HelpArticle.fromJson(Map<String, Object?> j) => HelpArticle(
    j['id']! as String,
    LocalText.fromJson(j['title']),
    LocalText.fromJson(j['body']),
    tags: [for (final t in (j['tags'] as List? ?? const [])) '$t'],
    screen: j['screen'] as String?,
  );
  final String id;
  final LocalText title, body;

  /// Extra search words (synonyms, English and Arabic spellings).
  final List<String> tags;

  /// The screen whose «?» button opens this article first.
  final String? screen;
}

/// Offline help search: words are normalized with [ArabicNormalizer] (so
/// «طابعه» finds «طابعة», «أ» finds «ا»), a leading «ال» is ignored, and
/// title/tag hits rank above body hits.
@immutable
class HelpCenter {
  HelpCenter(List<HelpArticle> articles) : articles = List.unmodifiable(articles);

  factory HelpCenter.fromJson(Map<String, Object?> j) => HelpCenter([
    for (final a in (j['articles']! as List).cast<Map<String, Object?>>()) HelpArticle.fromJson(a),
  ]);

  final List<HelpArticle> articles;

  static List<String> _words(String s) => [
    for (final w in ArabicNormalizer.normalize(
      s.toLowerCase(),
    ).split(RegExp(r'[^\p{L}\p{N}]+', unicode: true)))
      if (w.length > 1) (w.startsWith('ال') && w.length > 3) ? w.substring(2) : w,
  ];

  HelpArticle? byId(String id) => articles.where((a) => a.id == id).firstOrNull;

  HelpArticle? forScreen(String screen) => articles.where((a) => a.screen == screen).firstOrNull;

  /// Articles matching every query word (prefix match), best first. An
  /// empty query returns all articles.
  List<HelpArticle> search(String query) {
    final q = _words(query);
    if (q.isEmpty) return articles;
    final scored = <(HelpArticle, int)>[];
    for (final a in articles) {
      final head = _words('${a.title.ar} ${a.title.en} ${a.tags.join(' ')}');
      final body = _words('${a.body.ar} ${a.body.en}');
      var score = 0;
      var all = true;
      for (final w in q) {
        if (head.any((h) => h.startsWith(w))) {
          score += 3;
        } else if (body.any((b) => b.startsWith(w))) {
          score += 1;
        } else {
          all = false;
          break;
        }
      }
      if (all) scored.add((a, score));
    }
    scored.sort((x, y) => y.$2.compareTo(x.$2));
    return [for (final s in scored) s.$1];
  }
}
