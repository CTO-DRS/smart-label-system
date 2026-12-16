/// Thrown when a value cannot be encoded natively in a printer language.
class PrinterEncodingException implements Exception {
  PrinterEncodingException(this.message);
  final String message;
  @override
  String toString() => 'PrinterEncodingException: $message';
}

/// True when every character of [s] is printable 7-bit ASCII (0x20–0x7E):
/// the only characters this app sends inside EPL2/ZPL native fields. Anything
/// else (Arabic, accents, emoji) is rendered as a bitmap by the planner.
bool isPrintableAscii(String s) {
  for (final c in s.codeUnits) {
    if (c < 0x20 || c > 0x7E) return false;
  }
  return true;
}

/// Removes characters that could break the command stream: CR and LF end a
/// command line (EPL Programming Guide p.23), other C0 controls and DEL have
/// command meanings (e.g. ASCII 06 field delimiter, p.54).
String stripControls(String s) {
  final sb = StringBuffer();
  for (final r in s.runes) {
    if (r < 0x20 || r == 0x7F) continue;
    sb.writeCharCode(r);
  }
  return sb.toString();
}

/// Builds an EPL2 `"DATA"` field: control characters are removed, then
/// backslash and double quote are escaped as `\\` and `\"` (pp.22, 44, 52).
/// Throws [PrinterEncodingException] for non-ASCII input instead of letting
/// the printer print the wrong glyphs from code page 437 (p.31).
String epl2Quoted(String value) {
  final clean = stripControls(value);
  if (!isPrintableAscii(clean)) {
    throw PrinterEncodingException('non-ASCII data cannot be sent as native EPL2 text');
  }
  return '"${clean.replaceAll(r'\', r'\\').replaceAll('"', r'\"')}"';
}

/// Builds a ZPL `^FH^FD…^FS` field body. `^FH` makes `_` the hexadecimal
/// indicator (ZPL II Programming Guide 45541L-004 p.141), so the control
/// prefixes `^` and `~` and the indicator itself are written as `_5E`, `_7E`
/// and `_5F`; control characters are removed. Non-ASCII is rejected.
String zplFieldData(String value) {
  final clean = stripControls(value);
  if (!isPrintableAscii(clean)) {
    throw PrinterEncodingException('non-ASCII data cannot be sent as native ZPL text');
  }
  final body = clean.replaceAll('_', '_5F').replaceAll('^', '_5E').replaceAll('~', '_7E');
  return '^FH^FD$body^FS';
}
