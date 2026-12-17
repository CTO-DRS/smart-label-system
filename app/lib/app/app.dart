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
      theme: SlsTheme.light(),
      darkTheme: SlsTheme.dark(),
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
      builder: (context, child) => GlobalShortcuts(
        router: router,
        child: CoachLayer(router: router, child: child ?? const SizedBox()),
      ),
    );
  }
}
