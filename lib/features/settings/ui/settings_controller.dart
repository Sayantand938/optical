import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/core.dart';
import '../../auth/auth.dart';
import '../data/settings_store.dart';
import '../domain/app_settings.dart';
import '../domain/shop_details.dart';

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

final shopDetailsStoreProvider = Provider<ShopDetailsStore>(
  (ref) => PrefsShopDetailsStore(ref.watch(sharedPreferencesProvider)),
);

final shopDetailsProvider =
    NotifierProvider<ShopDetailsController, ShopDetails>(
      ShopDetailsController.new,
    );

class ShopDetailsController extends Notifier<ShopDetails> {
  @override
  ShopDetails build() => ref.read(shopDetailsStoreProvider).read();

  /// Owner only: [role] is the acting user's, checked here, not just in the UI.
  Future<void> save(ShopDetails details, UserRole role) async {
    if (!Permissions(role).canEditShopDetails) {
      throw const DomainException('Only the owner can change the shop details');
    }
    final next = details.tidy();
    await ref.read(shopDetailsStoreProvider).write(next);
    state = next;
  }
}
