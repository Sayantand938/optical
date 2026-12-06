import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/core.dart';
import '../data/settings_store.dart';
import '../domain/app_settings.dart';

final settingsStoreProvider = Provider<SettingsStore>(
  (ref) => PrefsSettingsStore(ref.watch(sharedPreferencesProvider)),
);

final settingsProvider = NotifierProvider<SettingsController, AppSettings>(
  SettingsController.new,
);

class SettingsController extends Notifier<AppSettings> {
  @override
  AppSettings build() => ref.read(settingsStoreProvider).read();

  Future<void> setPalette(String id) => _save(state.copyWith(paletteId: id));

  Future<void> setMode(AppearanceMode mode) =>
      _save(state.copyWith(mode: mode));

  Future<void> _save(AppSettings next) async {
    state = next; // apply immediately; persisting can lag behind
    await ref.read(settingsStoreProvider).write(next);
  }
}
