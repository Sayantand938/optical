import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'core/palettes.dart';
import 'core/router.dart';
import 'core/theme.dart';
import 'features/settings/domain/app_settings.dart';
import 'features/settings/ui/settings_controller.dart';
import 'core/config.dart';

class OpticalApp extends ConsumerWidget {
  const OpticalApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);
    final palette = paletteById(settings.paletteId);
    return MaterialApp.router(
      title: AppConfig.name,
      debugShowCheckedModeBanner: false,
      theme: buildTheme(Brightness.light, palette),
      darkTheme: buildTheme(Brightness.dark, palette),
      themeMode: switch (settings.mode) {
        AppearanceMode.system => ThemeMode.system,
        AppearanceMode.light => ThemeMode.light,
        AppearanceMode.dark => ThemeMode.dark,
      },
      themeAnimationDuration: Timings.theme,
      themeAnimationCurve: Curves.easeInOut,
      routerConfig: ref.watch(routerProvider),
    );
  }
}
