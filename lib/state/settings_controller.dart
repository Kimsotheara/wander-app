import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'providers.dart';

enum DistanceUnit {
  kilometers('Kilometers'),
  miles('Miles');

  const DistanceUnit(this.label);

  final String label;
}

/// User preferences, persisted across launches.
@immutable
class Settings {
  const Settings({
    required this.themeMode,
    required this.radiusKm,
    required this.unit,
  });

  final ThemeMode themeMode;

  /// Default nearby-search radius.
  final int radiusKm;
  final DistanceUnit unit;

  static const radiusOptionsKm = [1, 5, 10, 20, 50];

  Settings copyWith({ThemeMode? themeMode, int? radiusKm, DistanceUnit? unit}) {
    return Settings(
      themeMode: themeMode ?? this.themeMode,
      radiusKm: radiusKm ?? this.radiusKm,
      unit: unit ?? this.unit,
    );
  }
}

final settingsProvider =
    NotifierProvider<SettingsController, Settings>(SettingsController.new);

class SettingsController extends Notifier<Settings> {
  static const _themeKey = 'settings.themeMode';
  static const _radiusKey = 'settings.radiusKm';
  static const _unitKey = 'settings.unit';

  @override
  Settings build() {
    final prefs = ref.read(sharedPreferencesProvider);
    return Settings(
      themeMode: ThemeMode.values.asNameMap()[prefs.getString(_themeKey)] ??
          ThemeMode.system,
      radiusKm: prefs.getInt(_radiusKey) ?? 20,
      unit: DistanceUnit.values.asNameMap()[prefs.getString(_unitKey)] ??
          DistanceUnit.kilometers,
    );
  }

  void setThemeMode(ThemeMode mode) {
    state = state.copyWith(themeMode: mode);
    ref.read(sharedPreferencesProvider).setString(_themeKey, mode.name);
  }

  void setRadiusKm(int radiusKm) {
    state = state.copyWith(radiusKm: radiusKm);
    ref.read(sharedPreferencesProvider).setInt(_radiusKey, radiusKm);
  }

  void setUnit(DistanceUnit unit) {
    state = state.copyWith(unit: unit);
    ref.read(sharedPreferencesProvider).setString(_unitKey, unit.name);
  }
}
