import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/core.dart';
import '../domain/order_draft.dart';

/// Keeps the draft per device in shared_preferences, outside the database, so
/// it never touches the schema version that backups depend on.
class PrefsOrderDraftStore implements OrderDraftStore {
  PrefsOrderDraftStore(this._prefs);
  final SharedPreferences _prefs;
  static const _key = StorageKeys.orderDraft;

  @override
  OrderDraft? read() {
    final raw = _prefs.getString(_key);
    if (raw == null) return null;
    try {
      return OrderDraft.fromJson(
        (jsonDecode(raw) as Map).cast<String, Object?>(),
      );
    } catch (_) {
      return null;
    }
  }

  @override
  Future<void> write(OrderDraft draft) => draft.isEmpty
      ? clear()
      : _prefs.setString(_key, jsonEncode(draft.toJson()));

  @override
  Future<void> clear() => _prefs.remove(_key);
}
