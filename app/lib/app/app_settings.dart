import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/repositories/settings_repository.dart';
import 'providers.dart';

@immutable
class AppSettings {
  const AppSettings({this.themeMode = ThemeMode.system, this.locale = const Locale('ar')});
  final ThemeMode themeMode;
  final Locale locale;

  AppSettings copyWith({ThemeMode? themeMode, Locale? locale}) =>
      AppSettings(themeMode: themeMode ?? this.themeMode, locale: locale ?? this.locale);

  static AppSettings fromStored(String? theme, String? locale) => AppSettings(
    themeMode: ThemeMode.values.firstWhere((m) => m.name == theme, orElse: () => ThemeMode.system),
    locale: Locale(locale == 'en' ? 'en' : 'ar'),
  );
}

/// Initial settings, read before `runApp` so the first frame already has
/// the right theme and direction. Overridden in bootstrap/tests.
final initialSettingsProvider = Provider<AppSettings>((ref) => const AppSettings());

class AppSettingsController extends Notifier<AppSettings> {
  @override
  AppSettings build() => ref.read(initialSettingsProvider);

  SettingsRepository get _repo => ref.read(settingsRepositoryProvider);

  Future<void> setThemeMode(ThemeMode mode) async {
    state = state.copyWith(themeMode: mode);
    await _repo.write(SettingsRepository.themeMode, mode.name);
  }

  Future<void> setLocale(Locale locale) async {
    state = state.copyWith(locale: locale);
    await _repo.write(SettingsRepository.locale, locale.languageCode);
  }
}

final appSettingsProvider = NotifierProvider<AppSettingsController, AppSettings>(
  AppSettingsController.new,
);

/// Loads stored settings (used by bootstrap).
Future<AppSettings> loadAppSettings(SettingsRepository repo) async => AppSettings.fromStored(
  await repo.readString(SettingsRepository.themeMode),
  await repo.readString(SettingsRepository.locale),
);
