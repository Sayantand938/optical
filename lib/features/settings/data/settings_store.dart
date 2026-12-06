import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/core.dart';

import '../domain/app_settings.dart';
import '../domain/shop_details.dart';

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

/// Where [ShopDetails] are remembered. Per device, like the look-and-feel
/// settings: a database table would need a schema bump, which would make
/// every existing backup unrestorable.
abstract interface class ShopDetailsStore {
  ShopDetails read();
  Future<void> write(ShopDetails details);
}

class PrefsShopDetailsStore implements ShopDetailsStore {
  PrefsShopDetailsStore(this._prefs);
  final SharedPreferences _prefs;

  @override
  ShopDetails read() {
    final raw = _prefs.getString(StorageKeys.shopDetails);
    if (raw == null) return const ShopDetails();
    try {
      return ShopDetails.fromJson(
        (jsonDecode(raw) as Map).cast<String, Object?>(),
      );
    } catch (_) {
      return const ShopDetails(); // unreadable: start blank, don't crash
    }
  }

  @override
  Future<void> write(ShopDetails details) =>
      _prefs.setString(StorageKeys.shopDetails, jsonEncode(details.toJson()));
}
