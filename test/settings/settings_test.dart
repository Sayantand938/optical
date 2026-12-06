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
}
