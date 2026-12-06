import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/core.dart';

/// Remembers who is logged in until they log out (no auto-timeout).
abstract interface class SessionStore {
  String? read();
  Future<void> write(String userId);
  Future<void> clear();
}

class PrefsSessionStore implements SessionStore {
  PrefsSessionStore(this._prefs);
  final SharedPreferences _prefs;
  static const _key = StorageKeys.sessionUserId;

  @override
  String? read() => _prefs.getString(_key);

  @override
  Future<void> write(String userId) => _prefs.setString(_key, userId);

  @override
  Future<void> clear() => _prefs.remove(_key);
}
