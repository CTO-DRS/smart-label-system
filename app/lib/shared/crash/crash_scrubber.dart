/// Removes personal data from crash text before it is stored (ADR 0019):
/// label contents (quoted strings and Arabic text), file paths, IP
/// addresses, e-mail addresses, URLs and long numbers (barcodes, phones).
/// Code locations (`package:sls_app/...dart:12:3`) and Dart type names stay,
/// so a report is still useful for fixing the bug.
String scrubCrashText(String input) {
  var s = input;
  // Quoted strings first: they usually carry user text ("حليب", '6281…').
  s = s.replaceAllMapped(RegExp(r'"[^"\n]*"|“[^”\n]*”|«[^»\n]*»'), (_) => '"‹text›"');
  s = s.replaceAllMapped(RegExp(r"'(?!package:|dart:)[^'\n]*'"), (_) => "'‹text›'");
  s = s.replaceAll(RegExp(r'[\w.+-]+@[\w-]+(\.[\w-]+)+'), '‹email›');
  s = s.replaceAll(RegExp(r'(?:https?|wss?|ftp)://[^\s)]+', caseSensitive: false), '‹url›');
  // file:// URIs and absolute paths (Windows, UNC, POSIX). package: and
  // dart: URIs are code locations, not user files, and are kept.
  s = s.replaceAll(RegExp(r'file:///?[^\s)]+'), '‹path›');
  s = s.replaceAll(RegExp(r'\b[A-Za-z]:[\\/][^\s)"]*'), '‹path›');
  s = s.replaceAll(RegExp(r'\\\\[^\s)"\\]+\\[^\s)"]*'), '‹path›');
  s = s.replaceAll(
    RegExp(r'(?<![\w:])/(?:home|Users|data|storage|sdcard|mnt|tmp|var|private|root|media|Volumes)/[^\s)"]*'),
    '‹path›',
  );
  // IPv6 (with :: compression, optional zone/port); before IPv4 so a mapped
  // address goes whole. Needs "::" or 3+ groups so code positions stay.
  s = s.replaceAll(
    RegExp(
      r'(?<![\w.:])(?=[0-9a-fA-F:]*::|(?:[0-9a-fA-F]{1,4}:){3})[0-9a-fA-F]{0,4}'
      r'(?::[0-9a-fA-F]{0,4}){2,7}(?:%\w+)?(?![\w.:])',
    ),
    '‹ip›',
  );
  s = s.replaceAll(
    RegExp(r'\b(?:25[0-5]|2[0-4]\d|1?\d?\d)(?:\.(?:25[0-5]|2[0-4]\d|1?\d?\d)){3}(?::\d+)?\b'),
    '‹ip›',
  );
  // Arabic letters (label contents, product and user names); a phrase of
  // several words becomes one marker.
  s = s.replaceAll(RegExp('[\u0600-\u06FF\u0750-\u077F\u08A0-\u08FF\uFB50-\uFDFF\uFE70-\uFEFC]+'), '‹ar›');
  s = s.replaceAll(RegExp(r'‹ar›(?:\s+‹ar›)+'), '‹ar›');
  // Long digit runs (barcodes, phone numbers, prices with many digits), but
  // keep `file.dart:123:45` positions (preceded by ':').
  s = s.replaceAll(RegExp(r'(?<![:\d])\d{6,}'), '‹n›');
  return s;
}
