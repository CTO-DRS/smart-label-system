import 'package:meta/meta.dart';

import '../arabic_normalizer.dart';

/// What a palette entry does when picked.
enum PaletteKind { action, route, file, design, product }

/// One searchable entry of the Ctrl+K command palette. Titles are given in
/// both languages so an Arabic query finds an English-UI entry and back.
@immutable
class PaletteEntry {
  const PaletteEntry({
    required this.id,
    required this.titleAr,
    required this.titleEn,
    this.kind = PaletteKind.action,
    this.keywords = const [],
    this.shortcut,
    this.subtitle,
    this.boost = 0,
  });

  final String id;
  final String titleAr;
  final String titleEn;
  final PaletteKind kind;

  /// Extra words (synonyms, route paths, file names) matched like titles.
  final List<String> keywords;

  /// Shown on the right, e.g. `Ctrl+N`.
  final String? shortcut;
  final String? subtitle;

  /// Added to the score; recent items get a small boost.
  final int boost;
}

@immutable
class PaletteHit {
  const PaletteHit(this.entry, this.score);
  final PaletteEntry entry;
  final int score;
}

/// Fuzzy search for the command palette (pure Dart).
///
/// Every query word must match some field of the entry. Per word, the best
/// of: whole word equal (100), word prefix (80), substring (55), or an
/// in-order subsequence of the letters (10–40, tighter is better). Arabic is
/// normalized (hamza/alef forms, taa marbuta, Arabic digits) and a leading
/// «ال» is ignored. Titles count fully, keywords at 70 %.
abstract final class PaletteSearch {
  static String norm(String s) {
    final n = ArabicNormalizer.normalize(s).toLowerCase();
    return n
        .split(RegExp(r'[\s/\-_+.]+'))
        .where((w) => w.isNotEmpty)
        .map((w) => w.startsWith('ال') && w.length > 3 ? w.substring(2) : w)
        .join(' ');
  }

  static List<PaletteHit> search(String query, Iterable<PaletteEntry> entries, {int limit = 30}) {
    final words = norm(query).split(' ').where((w) => w.isNotEmpty).toList();
    final hits = <PaletteHit>[];
    var order = 0;
    final index = <PaletteEntry, int>{};
    for (final e in entries) {
      index[e] = order++;
      if (words.isEmpty) {
        hits.add(PaletteHit(e, e.boost));
        continue;
      }
      final titles = '${norm(e.titleAr)} ${norm(e.titleEn)}'.split(' ');
      final keys = norm(e.keywords.join(' ')).split(' ');
      var total = 0;
      var ok = true;
      for (final w in words) {
        final t = _best(w, titles);
        final k = (_best(w, keys) * 7) ~/ 10;
        final s = t > k ? t : k;
        if (s == 0) {
          ok = false;
          break;
        }
        total += s;
      }
      if (ok) hits.add(PaletteHit(e, total ~/ words.length + e.boost));
    }
    hits.sort((a, b) {
      final c = b.score.compareTo(a.score);
      return c != 0 ? c : index[a.entry]!.compareTo(index[b.entry]!);
    });
    return hits.take(limit).toList();
  }

  static int _best(String q, List<String> words) {
    var best = 0;
    for (final w in words) {
      if (w.isEmpty) continue;
      final s = _score(q, w);
      if (s > best) best = s;
      if (best == 100) break;
    }
    return best;
  }

  static int _score(String q, String w) {
    if (w == q) return 100;
    if (w.startsWith(q)) return 80;
    if (w.contains(q)) return 55;
    if (q.length < 2) return 0;
    // Subsequence: every query letter appears in order.
    var i = 0, first = -1, last = -1;
    for (var j = 0; j < w.length && i < q.length; j++) {
      if (w.codeUnitAt(j) == q.codeUnitAt(i)) {
        if (first < 0) first = j;
        last = j;
        i++;
      }
    }
    if (i < q.length) return 0;
    final spread = last - first + 1;
    final tight = (q.length * 30) ~/ spread;
    return 10 + tight;
  }
}
