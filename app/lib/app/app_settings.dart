import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/repositories/settings_repository.dart';
import 'providers.dart';

/// Length unit shown to the user. Documents always store hundredths of a
/// millimetre (ADR 0002); this only changes how sizes are displayed/typed.
enum LengthUnit { mm, inch }

@immutable
class AppSettings {
  const AppSettings({
    this.themeMode = ThemeMode.system,
    this.locale = const Locale('ar'),
    this.unit = LengthUnit.mm,
    this.offLookup = false,
    this.highContrast = false,
    this.textScale = 0,
  });
  final ThemeMode themeMode;
  final Locale locale;
  final LengthUnit unit;

  /// Open Food Facts name lookup after a scan. Off by default (privacy).
  final bool offLookup;

  /// Accessibility (ADR 0019): high-contrast theme, and a fixed text scale
  /// (`0` = follow the system, capped at [maxTextScale]).
  final bool highContrast;
  final double textScale;

  static const maxTextScale = 2.0;
  static const textScales = [0.0, 1.0, 1.3, 1.6, 2.0];

  AppSettings copyWith({
    ThemeMode? themeMode,
    Locale? locale,
    LengthUnit? unit,
    bool? offLookup,
    bool? highContrast,
    double? textScale,
  }) => AppSettings(
    themeMode: themeMode ?? this.themeMode,
    locale: locale ?? this.locale,
    unit: unit ?? this.unit,
    offLookup: offLookup ?? this.offLookup,
    highContrast: highContrast ?? this.highContrast,
    textScale: textScale ?? this.textScale,
  );

  static AppSettings fromStored(
    String? theme,
    String? locale, {
    String? unit,
    bool? offLookup,
    bool? highContrast,
    num? textScale,
  }) => AppSettings(
        themeMode: ThemeMode.values.firstWhere(
          (m) => m.name == theme,
          orElse: () => ThemeMode.system,
        ),
        locale: Locale(locale == 'en' ? 'en' : 'ar'),
        unit: unit == 'inch' ? LengthUnit.inch : LengthUnit.mm,
        offLookup: offLookup ?? false,
        highContrast: highContrast ?? false,
        textScale: textScale == null ? 0 : textScale.toDouble().clamp(0, maxTextScale),
      );
}

/// Formats a length in hundredths of a millimetre in the chosen unit:
/// `50` / `1.97 in`.
String formatLength(int hmm, LengthUnit unit) => switch (unit) {
  LengthUnit.mm => (hmm % 100 == 0 ? '${hmm ~/ 100}' : (hmm / 100).toStringAsFixed(1)),
  LengthUnit.inch => '${(hmm / 2540).toStringAsFixed(2)} in',
};

/// `50×25` (mm) or `1.97×0.98 in`.
String formatSize(int w, int h, LengthUnit unit) => unit == LengthUnit.mm
    ? '${formatLength(w, unit)}×${formatLength(h, unit)}'
    : '${(w / 2540).toStringAsFixed(2)}×${(h / 2540).toStringAsFixed(2)} in';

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

  Future<void> setUnit(LengthUnit unit) async {
    state = state.copyWith(unit: unit);
    await _repo.write(SettingsRepository.units, unit.name);
  }

  Future<void> setHighContrast(bool on) async {
    state = state.copyWith(highContrast: on);
    await _repo.write(SettingsRepository.highContrast, on);
  }

  Future<void> setTextScale(double scale) async {
    state = state.copyWith(textScale: scale);
    await _repo.write(SettingsRepository.textScale, scale);
  }

  Future<void> setOffLookup(bool on) async {
    state = state.copyWith(offLookup: on);
    await _repo.write(SettingsRepository.offLookup, on);
  }
}

final appSettingsProvider = NotifierProvider<AppSettingsController, AppSettings>(
  AppSettingsController.new,
);

/// Loads stored settings (used by bootstrap).
Future<AppSettings> loadAppSettings(SettingsRepository repo) async => AppSettings.fromStored(
  await repo.readString(SettingsRepository.themeMode),
  await repo.readString(SettingsRepository.locale),
  unit: await repo.readString(SettingsRepository.units),
  offLookup: await repo.readBool(SettingsRepository.offLookup),
  highContrast: await repo.readBool(SettingsRepository.highContrast),
  textScale: switch (await repo.read(SettingsRepository.textScale)) {
    final num n => n,
    _ => null,
  },
);
