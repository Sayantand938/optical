import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:optical/core/core.dart';
import 'package:optical/features/settings/data/settings_store.dart';
import 'package:optical/features/settings/settings.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test('defaults to the first theme, following the system', () async {
    SharedPreferences.setMockInitialValues({});
    final store = PrefsSettingsStore(await SharedPreferences.getInstance());
    expect(store.read().paletteId, 'teal');
    expect(store.read().mode, AppearanceMode.system);
  });

  test('choices survive a restart', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    await PrefsSettingsStore(prefs)
        .write(const AppSettings(paletteId: 'plum', mode: AppearanceMode.dark));

    final again = PrefsSettingsStore(prefs).read();
    expect(again.paletteId, 'plum');
    expect(again.mode, AppearanceMode.dark);
  });

  test('an unknown stored mode falls back to system', () async {
    SharedPreferences.setMockInitialValues({'settings_mode': 'sepia'});
    final store = PrefsSettingsStore(await SharedPreferences.getInstance());
    expect(store.read().mode, AppearanceMode.system);
  });

  test('the controller applies and persists changes', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final container = ProviderContainer(
      overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
    );
    addTearDown(container.dispose);

    final controller = container.read(settingsProvider.notifier);
    await controller.setPalette('graphite');
    await controller.setMode(AppearanceMode.light);

    expect(container.read(settingsProvider).paletteId, 'graphite');
    expect(container.read(settingsProvider).mode, AppearanceMode.light);
    expect(PrefsSettingsStore(prefs).read().paletteId, 'graphite');
  });

  group('shop details', () {
    const details = ShopDetails(
      name: '  Vision Care ',
      phone: '9876543210',
      email: 'shop@example.com',
      gstin: '22aaaaa0000a1z5',
    );

    test('start blank and show the app name', () async {
      SharedPreferences.setMockInitialValues({});
      final store = PrefsShopDetailsStore(
        await SharedPreferences.getInstance(),
      );
      expect(store.read().isEmpty, isTrue);
      expect(store.read().displayName, AppConfig.name);
    });

    test('the owner saves them tidied, and they survive a restart', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final container = ProviderContainer(
        overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
      );
      addTearDown(container.dispose);

      await container
          .read(shopDetailsProvider.notifier)
          .save(details, UserRole.owner);

      final now = container.read(shopDetailsProvider);
      expect(now.name, 'Vision Care');
      expect(now.gstin, '22AAAAA0000A1Z5');
      expect(PrefsShopDetailsStore(prefs).read(), now);
    });

    test('staff cannot change them', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final container = ProviderContainer(
        overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
      );
      addTearDown(container.dispose);
      await expectLater(
        container
            .read(shopDetailsProvider.notifier)
            .save(details, UserRole.staff),
        throwsA(isA<DomainException>()),
      );
      expect(container.read(shopDetailsProvider).isEmpty, isTrue);
    });

    test('unreadable stored text starts blank instead of crashing', () async {
      SharedPreferences.setMockInitialValues({'shop_details': 'not json'});
      final store = PrefsShopDetailsStore(
        await SharedPreferences.getInstance(),
      );
      expect(store.read().isEmpty, isTrue);
    });

    test('email and GSTIN checks accept blank and reject nonsense', () {
      expect(emailOptional(''), isNull);
      expect(emailOptional('a@b.co'), isNull);
      expect(emailOptional('a@b'), isNotNull);
      expect(gstinOptional(''), isNull);
      expect(gstinOptional('22AAAAA0000A1Z5'), isNull);
      expect(gstinOptional('123'), isNotNull);
    });
  });
}
