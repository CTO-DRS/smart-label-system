import 'package:sls_lan/sls_lan.dart';

import '../../../shared/l10n/gen/app_localizations.dart';

/// Arabic/English message for a LAN error code.
String lanErrorText(AppLocalizations l, LanException e) => switch (e.code) {
  LanError.badPin => l.lanErrBadPin,
  LanError.locked => l.lanErrLocked,
  LanError.rateLimited => l.lanErrRateLimited,
  LanError.unauthorized => l.lanErrUnauthorized,
  LanError.unknownPrinter => l.lanNoPrinters,
  LanError.printFailed => l.lanErrPrint(e.detail ?? ''),
  'too_wide' => l.lanErrTooWide,
  'unreachable' || 'timeout' || LanError.notFound => l.lanErrUnreachable,
  _ => l.lanErrOther(e.code),
};
