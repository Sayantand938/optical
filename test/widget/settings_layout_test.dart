import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:optical/core/core.dart';
import 'package:optical/features/auth/auth.dart';
import 'package:optical/features/backup/backup.dart';
import 'package:optical/features/settings/settings.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _owner = AppUser(
  id: 'u1',
  username: 'owner',
  displayName: 'Owner',
  role: UserRole.owner,
  isActive: true,
);

const _staff = AppUser(
  id: 'u2',
  username: 'asha',
  displayName: 'Asha Rao',
  role: UserRole.staff,
  isActive: false,
);

class _Users extends Fake implements UserRepository {
  @override
  Stream<List<AppUser>> watchAll() => Stream.value(const [_owner, _staff]);
}

void main() {
  // Settings has the theme grid and the shop form; Users and Backup are
  // bento pages: none may overflow.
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
        expect(find.text('Ocean'), findsOneWidget);
        // The form is far down a phone page, so scroll it into view (a
        // lazy list only builds, and so only checks, what is near the screen).
        await tester.scrollUntilVisible(
          find.text('Shop details'),
          300,
          scrollable: find.byType(Scrollable).first,
        );
        expect(tester.takeException(), isNull);
        expect(find.text('Shop details'), findsOneWidget);
      });
    }
  }

  for (final (label, size) in [
    ('phone', const Size(360, 800)),
    ('tablet', const Size(800, 900)),
    ('desktop', const Size(1440, 900)),
  ]) {
    for (final brightness in Brightness.values) {
      for (final (name, page, title) in [
        ('users', const UsersPage(), 'Add staff'),
        ('backup', const BackupPage(), 'Export'),
      ]) {
        testWidgets('$name, $label, ${brightness.name}', (tester) async {
          SharedPreferences.setMockInitialValues({});
          final prefs = await SharedPreferences.getInstance();
          await tester.binding.setSurfaceSize(size);
          addTearDown(() => tester.binding.setSurfaceSize(null));
          await tester.pumpWidget(
            ProviderScope(
              overrides: [
                sharedPreferencesProvider.overrideWithValue(prefs),
                currentUserProvider.overrideWithValue(_owner),
                userRepositoryProvider.overrideWithValue(_Users()),
              ],
              child: MaterialApp.router(
                theme: buildTheme(brightness, paletteById('teal')),
                routerConfig: GoRouter(
                  routes: [GoRoute(path: '/', builder: (_, _) => page)],
                ),
              ),
            ),
          );
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull);
          expect(find.text(title), findsWidgets);
        });
      }
    }
  }
}
