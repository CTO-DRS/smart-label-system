import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../designsystem/themes.dart';
import '../shared/l10n/gen/app_localizations.dart';
import '../features/smart/presentation/coach_layer.dart';
import 'app_settings.dart';
import 'global_shortcuts.dart';
import 'router.dart';

class SlsApp extends ConsumerWidget {
  const SlsApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(appSettingsProvider);
    final router = ref.watch(routerProvider);
    return MaterialApp.router(
      onGenerateTitle: (c) => AppLocalizations.of(c).appTitle,
      debugShowCheckedModeBanner: false,
      theme: settings.highContrast ? SlsTheme.highContrastLight() : SlsTheme.light(),
      darkTheme: settings.highContrast ? SlsTheme.highContrastDark() : SlsTheme.dark(),
      // Used when the OS high-contrast switch is on (Windows, iOS/macOS).
      highContrastTheme: SlsTheme.highContrastLight(),
      highContrastDarkTheme: SlsTheme.highContrastDark(),
      themeMode: settings.themeMode,
      locale: settings.locale,
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      routerConfig: router,
      builder: (context, child) => _A11yScope(
        settings: settings,
        child: GlobalShortcuts(
          router: router,
          child: CoachLayer(router: router, child: child ?? const SizedBox()),
        ),
      ),
    );
  }
}

/// Text scale: the user's fixed choice, else the system's capped at 200%
/// (the layouts are tested up to there). High contrast also asks for bold.
class _A11yScope extends StatelessWidget {
  const _A11yScope({required this.settings, required this.child});
  final AppSettings settings;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final mq = MediaQuery.of(context);
    final scaler = settings.textScale > 0
        ? TextScaler.linear(settings.textScale)
        : mq.textScaler.clamp(maxScaleFactor: AppSettings.maxTextScale);
    return MediaQuery(
      data: mq.copyWith(textScaler: scaler, boldText: mq.boldText || settings.highContrast),
      child: child,
    );
  }
}
