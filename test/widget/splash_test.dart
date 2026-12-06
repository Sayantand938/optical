import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:optical/core/core.dart';
import 'package:optical/core/ui/ui.dart';
import 'package:optical/features/shell/shell.dart';

void main() {
  testWidgets('the splash shows the brand, then tells the router it is done', (
    tester,
  ) async {
    final container = ProviderContainer();
    addTearDown(container.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          theme: buildTheme(Brightness.light, paletteById('teal')),
          home: const SplashPage(),
        ),
      ),
    );
    await tester.pump(Timings.splashIntro);

    expect(find.text(AppConfig.name), findsOneWidget);
    expect(find.byType(LensMark), findsOneWidget);
    expect(container.read(splashDoneProvider), isFalse);

    await tester.pump(Timings.splash);
    expect(container.read(splashDoneProvider), isTrue);
  });

  testWidgets('reduced motion shows it complete at once and leaves sooner', (
    tester,
  ) async {
    final container = ProviderContainer();
    addTearDown(container.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MediaQuery(
          data: const MediaQueryData(disableAnimations: true),
          child: MaterialApp(
            theme: buildTheme(Brightness.light, paletteById('teal')),
            home: const SplashPage(),
          ),
        ),
      ),
    );
    expect(find.text(AppConfig.name), findsOneWidget);
    await tester.pump(Timings.splashReduced);
    expect(container.read(splashDoneProvider), isTrue);
  });
}
