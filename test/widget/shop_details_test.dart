import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:optical/core/core.dart';
import 'package:optical/features/auth/auth.dart';
import 'package:optical/features/settings/settings.dart';
import 'package:optical/features/settings/ui/shop_details_section.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<ProviderContainer> _open(WidgetTester tester, UserRole role) async {
  SharedPreferences.setMockInitialValues({});
  final prefs = await SharedPreferences.getInstance();
  await tester.binding.setSurfaceSize(const Size(700, 1000));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        permissionsProvider.overrideWithValue(Permissions(role)),
        currentRoleProvider.overrideWithValue(role),
      ],
      child: MaterialApp(
        theme: buildTheme(Brightness.light, paletteById('teal')),
        home: const Scaffold(
          body: SingleChildScrollView(child: ShopDetailsSection()),
        ),
      ),
    ),
  );
  return ProviderScope.containerOf(
    tester.element(find.byType(ShopDetailsSection)),
  );
}

void main() {
  testWidgets('the owner edits the details and saves them', (tester) async {
    final container = await _open(tester, UserRole.owner);
    final save = find.widgetWithText(FilledButton, 'Save details');
    expect(tester.widget<FilledButton>(save).onPressed, isNull); // no change

    await tester.enterText(find.byType(TextField).at(0), 'Vision Care');
    await tester.enterText(find.byType(TextField).at(2), '9876543210');
    await tester.pump();
    expect(find.text('Vision Care'), findsWidgets); // the preview follows
    await tester.tap(save);
    await tester.pumpAndSettle();

    final saved = container.read(shopDetailsProvider);
    expect(saved.name, 'Vision Care');
    expect(saved.phone, '9876543210');
  });

  testWidgets('a bad email or GSTIN is flagged and nothing is saved', (
    tester,
  ) async {
    final container = await _open(tester, UserRole.owner);
    await tester.enterText(find.byType(TextField).at(3), 'not-an-email');
    await tester.enterText(find.byType(TextField).at(5), '123');
    await tester.pump();
    await tester.tap(find.widgetWithText(FilledButton, 'Save details'));
    await tester.pumpAndSettle();

    expect(find.text('Enter a valid email address'), findsOneWidget);
    expect(find.text('A GSTIN has 15 letters and digits'), findsOneWidget);
    expect(container.read(shopDetailsProvider).isEmpty, isTrue);
  });

  testWidgets('staff see the details but get no Save button', (tester) async {
    await _open(tester, UserRole.staff);
    expect(find.text('Save details'), findsNothing);
    expect(find.text('Only the owner can change these.'), findsOneWidget);
  });
}
