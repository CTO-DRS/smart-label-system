import 'package:sls_lan/sls_lan.dart';

import '../../../shared/l10n/gen/app_localizations.dart';

/// Arabic/English message for a LAN error code.
String lanErrorText(AppLocalizations l, LanException e) => switch (e.code) {
  LanError.badPin => l.lanErrBadPin,
  LanError.locked => l.lanErrLocked,
  LanError.rateLimited => l.lanErrRateLimited,
  LanError.unauthorized => l.lanErrUnauthorized,
  LanError.oldClient => l.lanErrOldClient,
  LanError.unknownPrinter => l.lanNoPrinters,
  LanError.printFailed => l.lanErrPrint(e.detail ?? ''),
  'too_wide' => l.lanErrTooWide,
  'unreachable' || 'timeout' || LanError.notFound => l.lanErrUnreachable,
  _ => l.lanErrOther(e.code),
};

/// Keeps sizes like «58×40» in reading order inside Arabic text (each
/// `W×H` becomes a left-to-right isolate).
String isolateSizes(String s) => s.replaceAllMapped(
  RegExp(r'\d+(?:[.,]\d+)?\s*[×xX]\s*\d+(?:[.,]\d+)?'),
  (m) => '\u2066${m[0]}\u2069',
);
