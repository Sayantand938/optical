import 'package:material_ui/material_ui.dart';

import 'enums.dart';
import 'palettes.dart';
import 'config.dart';

/// Corner radii used across the app, so shapes stay consistent.
abstract final class Radii {
  static const double small = 10;
  static const double medium = 14;
  static const double large = 20;
  static const double xl = 28;
}

/// A continuous-curvature ("squircle") rounded rectangle. Softer than a plain
/// rounded rectangle, and the main thing that keeps the app from looking like
/// stock Material.
OutlinedBorder squircle(double radius, {BorderSide side = BorderSide.none}) =>
    RoundedSuperellipseBorder(
      borderRadius: BorderRadius.circular(radius),
      side: side,
    );

/// Figures that line up in columns. Use for every amount.
const tabularFigures = [FontFeature.tabularFigures()];

/// Foreground and background for one order status.
class StatusTone {
  const StatusTone(this.fg, this.bg);
  final Color fg;
  final Color bg;
}

/// Colours beyond [ColorScheme]: hero gradient, accent glint and the fixed
/// status colours.
@immutable
class OpticalColors extends ThemeExtension<OpticalColors> {
  const OpticalColors({
    required this.heroA,
    required this.heroB,
    required this.glint,
    required this.onHero,
    required this.ordered,
    required this.inLab,
    required this.ready,
    required this.delivered,
    required this.cancelled,
  });

  final Color heroA;
  final Color heroB;
  final Color glint;

  /// Text on the hero gradient. Always light.
  final Color onHero;

  final StatusTone ordered;
  final StatusTone inLab;
  final StatusTone ready;
  final StatusTone delivered;
  final StatusTone cancelled;

  /// A soft red that stays readable on the hero gradient.
  Color get warnOnHero => const Color(0xFFFFB4A8);

  LinearGradient get heroGradient => LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [heroA, heroB],
  );

  StatusTone tone(OrderStatus s) => switch (s) {
    OrderStatus.ordered => ordered,
    OrderStatus.inLab => inLab,
    OrderStatus.ready => ready,
    OrderStatus.delivered => delivered,
    OrderStatus.cancelled => cancelled,
  };

  static OpticalColors of(PaletteTones t, Brightness b) {
    final dark = b == Brightness.dark;
    StatusTone tone(int fgL, int bgL, int fgD, int bgD) =>
        StatusTone(Color(dark ? fgD : fgL), Color(dark ? bgD : bgL));
    return OpticalColors(
      heroA: t.heroA,
      heroB: t.heroB,
      glint: t.glint,
      onHero: const Color(0xFFF4FBF9),
      ordered: tone(0xFF3C5A8C, 0xFFE3EAF6, 0xFF9DB8E8, 0xFF1C2840),
      inLab: tone(0xFF8A5A06, 0xFFFBEBC8, 0xFFF0C26B, 0xFF3A2C0E),
      ready: tone(0xFF0B6B4F, 0xFFD2F0E3, 0xFF7BE0B8, 0xFF0F3A2B),
      delivered: tone(0xFF4A524F, 0xFFE6E8E4, 0xFFA9B3AF, 0xFF232B29),
      cancelled: tone(0xFF8E3B36, 0xFFF4DEDB, 0xFFE8A29C, 0xFF3B1E1C),
    );
  }

  @override
  OpticalColors copyWith({Color? heroA, Color? heroB, Color? glint}) =>
      OpticalColors(
        heroA: heroA ?? this.heroA,
        heroB: heroB ?? this.heroB,
        glint: glint ?? this.glint,
        onHero: onHero,
        ordered: ordered,
        inLab: inLab,
        ready: ready,
        delivered: delivered,
        cancelled: cancelled,
      );

  @override
  OpticalColors lerp(OpticalColors? other, double t) {
    if (other == null) return this;
    StatusTone mix(StatusTone a, StatusTone b) =>
        StatusTone(Color.lerp(a.fg, b.fg, t)!, Color.lerp(a.bg, b.bg, t)!);
    return OpticalColors(
      heroA: Color.lerp(heroA, other.heroA, t)!,
      heroB: Color.lerp(heroB, other.heroB, t)!,
      glint: Color.lerp(glint, other.glint, t)!,
      onHero: Color.lerp(onHero, other.onHero, t)!,
      ordered: mix(ordered, other.ordered),
      inLab: mix(inLab, other.inLab),
      ready: mix(ready, other.ready),
      delivered: mix(delivered, other.delivered),
      cancelled: mix(cancelled, other.cancelled),
    );
  }
}

extension OpticalTheme on BuildContext {
  /// The app's extra colours. Falls back to the default palette when the
  /// widget is mounted under a plain `ThemeData` (some tests do that).
  OpticalColors get oc {
    final theme = Theme.of(this);
    return theme.extension<OpticalColors>() ??
        OpticalColors.of(
          appPalettes.first.tones(theme.brightness),
          theme.brightness,
        );
  }
}

ThemeData buildTheme(Brightness brightness, [AppPalette? palette]) {
  final p = palette ?? appPalettes.first;
  final t = p.tones(brightness);
  final dark = brightness == Brightness.dark;

  Color mixInk(double amount) => Color.lerp(t.paper, t.ink, amount)!;

  final base = ColorScheme.fromSeed(seedColor: p.seed, brightness: brightness);
  final scheme = base.copyWith(
    primary: t.primary,
    onPrimary: t.onPrimary,
    primaryContainer: t.primaryContainer,
    onPrimaryContainer: t.onPrimaryContainer,
    surface: t.paper,
    onSurface: t.ink,
    onSurfaceVariant: Color.lerp(t.ink, t.paper, dark ? 0.30 : 0.34),
    surfaceContainerLowest: t.card,
    surfaceContainerLow: t.card,
    surfaceContainer: mixInk(0.04),
    surfaceContainerHigh: mixInk(0.07),
    surfaceContainerHighest: mixInk(0.10),
    outline: Color.lerp(t.ink, t.paper, 0.55),
    outlineVariant: t.outline,
    error: dark ? const Color(0xFFF2A19B) : const Color(0xFFC0392F),
    onError: dark ? const Color(0xFF4A0F0B) : const Color(0xFFFFFFFF),
    errorContainer: dark ? const Color(0xFF4A1F1C) : const Color(0xFFFBE3E0),
    onErrorContainer: dark ? const Color(0xFFFFDAD6) : const Color(0xFF5C1510),
  );

  final shape = squircle(Radii.medium);
  OutlineInputBorder border(Color color, [double width = 1]) =>
      OutlineInputBorder(
        borderRadius: BorderRadius.circular(Radii.medium),
        borderSide: BorderSide(color: color, width: width),
      );

  TextStyle inter(
    double size,
    FontWeight weight, {
    double spacing = 0,
    double? height,
  }) => TextStyle(
    fontFamily: AppConfig.fontFamily,
    fontSize: size,
    fontWeight: weight,
    letterSpacing: spacing,
    height: height,
  );

  final text = Typography.material2021().black
      .apply(
        fontFamily: AppConfig.fontFamily,
        bodyColor: scheme.onSurface,
        displayColor: scheme.onSurface,
      )
      .copyWith(
        headlineLarge: inter(32, FontWeight.w800, spacing: -1.2, height: 1.1),
        headlineMedium: inter(28, FontWeight.w800, spacing: -0.9, height: 1.15),
        headlineSmall: inter(24, FontWeight.w800, spacing: -0.6, height: 1.2),
        titleLarge: inter(21, FontWeight.w700, spacing: -0.4),
        titleMedium: inter(16, FontWeight.w700, spacing: -0.2),
        titleSmall: inter(14, FontWeight.w700, spacing: -0.1),
        labelLarge: inter(14, FontWeight.w600),
        labelMedium: inter(12.5, FontWeight.w600),
        bodyLarge: inter(16, FontWeight.w400, height: 1.45),
        bodyMedium: inter(14, FontWeight.w400, height: 1.45),
        bodySmall: inter(12.5, FontWeight.w400, height: 1.4),
      )
      .apply(bodyColor: scheme.onSurface, displayColor: scheme.onSurface);

  final buttonText = inter(14, FontWeight.w700, spacing: -0.1);

  return ThemeData(
    useMaterial3: true,
    brightness: brightness,
    fontFamily: AppConfig.fontFamily,
    colorScheme: scheme,
    scaffoldBackgroundColor: scheme.surface,
    canvasColor: scheme.surface,
    visualDensity: VisualDensity.standard,
    splashFactory: InkSparkle.splashFactory,
    extensions: [OpticalColors.of(t, brightness)],
    textTheme: text,
    pageTransitionsTheme: const PageTransitionsTheme(
      builders: {
        TargetPlatform.android: FadeForwardsPageTransitionsBuilder(),
        TargetPlatform.linux: FadeForwardsPageTransitionsBuilder(),
        TargetPlatform.windows: FadeForwardsPageTransitionsBuilder(),
        TargetPlatform.macOS: FadeForwardsPageTransitionsBuilder(),
        TargetPlatform.iOS: FadeForwardsPageTransitionsBuilder(),
      },
    ),
    dividerTheme: DividerThemeData(
      color: scheme.outlineVariant,
      space: 1,
      thickness: 1,
    ),
    appBarTheme: AppBarThemeData(
      backgroundColor: scheme.surface,
      surfaceTintColor: Colors.transparent,
      scrolledUnderElevation: 0,
      elevation: 0,
      centerTitle: false,
      titleSpacing: 20,
      toolbarHeight: 64,
      titleTextStyle: inter(
        26,
        FontWeight.w800,
        spacing: -0.9,
      ).copyWith(color: scheme.onSurface),
    ),
    cardTheme: CardThemeData(
      color: scheme.surfaceContainerLowest,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      shape: squircle(
        Radii.large,
        side: BorderSide(color: scheme.outlineVariant),
      ),
    ),
    listTileTheme: ListTileThemeData(
      shape: squircle(Radii.large),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      titleTextStyle: inter(
        15,
        FontWeight.w700,
        spacing: -0.15,
      ).copyWith(color: scheme.onSurface),
      subtitleTextStyle: inter(
        13,
        FontWeight.w400,
      ).copyWith(color: scheme.onSurfaceVariant),
    ),
    inputDecorationTheme: InputDecorationThemeData(
      filled: true,
      fillColor: scheme.surfaceContainerLowest,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
      border: border(scheme.outlineVariant),
      enabledBorder: border(scheme.outlineVariant),
      focusedBorder: border(scheme.primary, 1.8),
      errorBorder: border(scheme.error),
      focusedErrorBorder: border(scheme.error, 1.8),
      disabledBorder: border(scheme.outlineVariant.withValues(alpha: 0.5)),
      labelStyle: TextStyle(color: scheme.onSurfaceVariant),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size(64, 50),
        padding: const EdgeInsets.symmetric(horizontal: 22),
        shape: shape,
        textStyle: buttonText,
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(64, 50),
        padding: const EdgeInsets.symmetric(horizontal: 22),
        shape: shape,
        side: BorderSide(color: scheme.outlineVariant),
        textStyle: buttonText,
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        minimumSize: const Size(48, 44),
        shape: shape,
        textStyle: buttonText,
      ),
    ),
    iconButtonTheme: IconButtonThemeData(
      style: IconButton.styleFrom(
        minimumSize: const Size(48, 48),
        shape: squircle(Radii.medium),
      ),
    ),
    floatingActionButtonTheme: FloatingActionButtonThemeData(
      elevation: 0,
      highlightElevation: 0,
      focusElevation: 0,
      hoverElevation: 0,
      backgroundColor: scheme.primary,
      foregroundColor: scheme.onPrimary,
      extendedTextStyle: buttonText,
      shape: squircle(Radii.large),
    ),
    chipTheme: ChipThemeData(
      shape: StadiumBorder(side: BorderSide(color: scheme.outlineVariant)),
      side: BorderSide(color: scheme.outlineVariant),
      backgroundColor: scheme.surfaceContainerLowest,
      selectedColor: scheme.primaryContainer,
      checkmarkColor: scheme.onPrimaryContainer,
      labelStyle: inter(13, FontWeight.w600).copyWith(color: scheme.onSurface),
      showCheckmark: false,
    ),
    searchBarTheme: SearchBarThemeData(
      elevation: const WidgetStatePropertyAll(0),
      backgroundColor: WidgetStatePropertyAll(scheme.surfaceContainerLowest),
      surfaceTintColor: const WidgetStatePropertyAll(Colors.transparent),
      side: WidgetStatePropertyAll(BorderSide(color: scheme.outlineVariant)),
      shape: WidgetStatePropertyAll(squircle(Radii.large)),
      padding: const WidgetStatePropertyAll(
        EdgeInsets.symmetric(horizontal: 18),
      ),
      constraints: const BoxConstraints(minHeight: 52),
      textStyle: WidgetStatePropertyAll(inter(15, FontWeight.w500)),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: scheme.surfaceContainerLowest,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      shape: squircle(Radii.xl, side: BorderSide(color: scheme.outlineVariant)),
      titleTextStyle: inter(
        20,
        FontWeight.w800,
        spacing: -0.5,
      ).copyWith(color: scheme.onSurface),
    ),
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: scheme.surfaceContainerLowest,
      surfaceTintColor: Colors.transparent,
      shape: squircle(Radii.xl),
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: t.ink,
      contentTextStyle: inter(14, FontWeight.w500).copyWith(color: t.paper),
      shape: squircle(Radii.medium),
      width: Sizes.snackBarWidth,
    ),
    popupMenuTheme: PopupMenuThemeData(
      color: scheme.surfaceContainerLowest,
      surfaceTintColor: Colors.transparent,
      elevation: 8,
      shadowColor: Colors.black.withValues(alpha: 0.25),
      shape: squircle(
        Radii.medium,
        side: BorderSide(color: scheme.outlineVariant),
      ),
    ),
    segmentedButtonTheme: SegmentedButtonThemeData(
      style: SegmentedButton.styleFrom(
        shape: squircle(Radii.medium),
        side: BorderSide(color: scheme.outlineVariant),
        textStyle: inter(13.5, FontWeight.w600),
        selectedBackgroundColor: scheme.primaryContainer,
        selectedForegroundColor: scheme.onPrimaryContainer,
      ),
    ),
    progressIndicatorTheme: ProgressIndicatorThemeData(color: scheme.primary),
  );
}
