import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/core.dart';

import '../domain/app_settings.dart';

/// Where [AppSettings] are remembered between runs.
abstract interface class SettingsStore {
  AppSettings read();
  Future<void> write(AppSettings settings);
}

class PrefsSettingsStore implements SettingsStore {
  PrefsSettingsStore(this._prefs);
  final SharedPreferences _prefs;

  static const _paletteKey = StorageKeys.settingsPalette;
  static const _modeKey = StorageKeys.settingsMode;

  @override
  AppSettings read() => AppSettings(
    paletteId: _prefs.getString(_paletteKey) ?? const AppSettings().paletteId,
    mode: AppearanceMode.values.firstWhere(
      (m) => m.name == _prefs.getString(_modeKey),
      orElse: () => AppearanceMode.system,
    ),
  );

  @override
  Future<void> write(AppSettings settings) async {
    await _prefs.setString(_paletteKey, settings.paletteId);
    await _prefs.setString(_modeKey, settings.mode.name);
  }
}
