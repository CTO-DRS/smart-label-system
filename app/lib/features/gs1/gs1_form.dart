import 'package:sls_core/sls_core.dart';

import '../../shared/l10n/gen/app_localizations.dart';

/// What the GS1 builder produced: the bracketed element string, or an
/// Arabic message saying what to fix.
typedef Gs1Build = ({String? bracketed, String? error});

/// Builds `(01)…(17)…(10)…(21)…` from the builder's fields. Values may not
/// contain brackets: the bracketed form stored in the design could not be
/// read back (a known limit, ADR 0017).
Gs1Build buildGs1(
  AppLocalizations l, {
  required String gtin,
  DateTime? expiry,
  String batch = '',
  String serial = '',
  DateTime? today,
}) {
  final els = <Gs1Element>[];
  final g = gtin.trim();
  if (g.isNotEmpty) {
    final g14 = gtin14(g);
    if (g14 == null) return (bracketed: null, error: l.gs1ErrGtin);
    els.add(Gs1Element(Gs1Ais.gtin, g14));
  }
  if (expiry != null) {
    try {
      els.add(Gs1Element(Gs1Ais.expiry, calendarToGs1Date(expiry, today: today)));
    } on RangeError {
      return (bracketed: null, error: l.gs1ErrDate);
    }
  }
  for (final (ai, v) in [(Gs1Ais.batch, batch.trim()), (Gs1Ais.serial, serial.trim())]) {
    if (v.isEmpty) continue;
    if (v.contains('(') || v.contains(')')) return (bracketed: null, error: l.gs1ErrBracket);
    els.add(Gs1Element(ai, v));
  }
  try {
    return (bracketed: Gs1Message.validated(els, today: today).bracketed, error: null);
  } on Gs1Exception catch (e) {
    return (bracketed: null, error: gs1ErrorText(l, e.code, e.ai));
  }
}

/// Arabic text for a [Gs1Exception] code.
String gs1ErrorText(AppLocalizations l, String code, [String? ai]) => switch (code) {
  'empty' => l.gs1ErrEmpty,
  'length' => l.gs1ErrLength('(${ai ?? ''})'),
  'charset' => l.gs1ErrCharset('(${ai ?? ''})'),
  'check_digit' => l.gs1ErrGtin,
  'date' => l.gs1ErrDate,
  'duplicate' => l.gs1ErrDuplicate('(${ai ?? ''})'),
  _ => l.gs1ErrSyntax,
};
