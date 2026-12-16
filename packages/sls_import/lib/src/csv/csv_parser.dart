/// RFC 4180 CSV parsing with delimiter detection.
///
/// Handles quoted fields with embedded delimiters, quotes (`""`) and line
/// breaks, CRLF/LF/CR line endings and a missing final newline. Arabic text
/// passes through unchanged (the parser works on UTF-16 code units and only
/// the delimiter, quote and line breaks are special).
abstract final class CsvParser {
  static const candidates = [',', ';', '\t', '|'];

  /// Picks the delimiter that splits the first lines into the most
  /// consistent column count (> 1), ignoring delimiters inside quotes.
  /// Falls back to `,`.
  static String detectDelimiter(String text, {int sampleLines = 20}) {
    String? best;
    var bestScore = 0.0;
    for (final d in candidates) {
      final rows = parse(text, delimiter: d, maxRows: sampleLines);
      if (rows.isEmpty) continue;
      final counts = rows.map((r) => r.length).toList();
      final first = counts.first;
      if (first < 2) continue;
      final same = counts.where((c) => c == first).length / counts.length;
      final score = same * 1000 + first;
      if (score > bestScore) {
        bestScore = score;
        best = d;
      }
    }
    return best ?? ',';
  }

  /// Parses [text] into rows of fields. Blank lines are skipped.
  static List<List<String>> parse(String text, {String delimiter = ',', int? maxRows}) {
    if (delimiter.length != 1 || delimiter == '"') {
      throw ArgumentError.value(delimiter, 'delimiter');
    }
    final d = delimiter.codeUnitAt(0);
    const q = 0x22, cr = 0x0D, lf = 0x0A;
    final rows = <List<String>>[];
    var row = <String>[];
    final field = StringBuffer();
    var inQuotes = false;
    var fieldStarted = false;
    void endField() {
      row.add(field.toString());
      field.clear();
      fieldStarted = false;
    }

    bool endRow() {
      endField();
      final blank = row.length == 1 && row.first.isEmpty;
      if (!blank) rows.add(row);
      row = <String>[];
      return maxRows != null && rows.length >= maxRows;
    }

    final n = text.length;
    for (var i = 0; i < n; i++) {
      final c = text.codeUnitAt(i);
      if (inQuotes) {
        if (c == q) {
          if (i + 1 < n && text.codeUnitAt(i + 1) == q) {
            field.writeCharCode(q);
            i++;
          } else {
            inQuotes = false;
          }
        } else {
          field.writeCharCode(c);
        }
        continue;
      }
      if (c == q && !fieldStarted && field.isEmpty) {
        inQuotes = true;
        fieldStarted = true;
      } else if (c == d) {
        endField();
      } else if (c == cr || c == lf) {
        if (c == cr && i + 1 < n && text.codeUnitAt(i + 1) == lf) i++;
        if (endRow()) return rows;
      } else {
        field.writeCharCode(c);
        fieldStarted = true;
      }
    }
    if (field.isNotEmpty || row.isNotEmpty || fieldStarted) endRow();
    return rows;
  }
}
