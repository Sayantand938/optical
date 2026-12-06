import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:optical/core/core.dart';
import 'package:optical/features/auth/auth.dart';
import 'package:optical/features/settings/settings.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _owner = AppUser(
  id: 'u1',
  username: 'owner',
  displayName: 'Owner',
  role: UserRole.owner,
  isActive: true,
);

void main() {
  // Settings has the theme grid and the shop form: neither may overflow.
  for (final (label, size) in [
    ('phone', const Size(360, 800)),
    ('tablet', const Size(800, 900)),
    ('desktop', const Size(1440, 900)),
  ]) {
    for (final brightness in Brightness.values) {
      testWidgets('settings, $label, ${brightness.name}', (tester) async {
        SharedPreferences.setMockInitialValues({});
        final prefs = await SharedPreferences.getInstance();
        await tester.binding.setSurfaceSize(size);
        addTearDown(() => tester.binding.setSurfaceSize(null));
        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              sharedPreferencesProvider.overrideWithValue(prefs),
              currentUserProvider.overrideWithValue(_owner),
            ],
            child: MaterialApp.router(
              theme: buildTheme(brightness, paletteById('teal')),
              routerConfig: GoRouter(
                routes: [
                  GoRoute(path: '/', builder: (_, _) => const SettingsPage()),
                ],
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        expect(find.text('Shop details'), findsOneWidget);
        expect(find.text('Ocean'), findsOneWidget);
      });
    }
  }
}
