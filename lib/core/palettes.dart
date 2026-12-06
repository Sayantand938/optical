import 'package:material_ui/material_ui.dart';

/// Colours for one brightness of a [AppPalette].
class PaletteTones {
  const PaletteTones({
    required this.primary,
    required this.onPrimary,
    required this.primaryContainer,
    required this.onPrimaryContainer,
    required this.paper,
    required this.card,
    required this.ink,
    required this.outline,
    required this.heroA,
    required this.heroB,
    required this.glint,
  });

  final Color primary;
  final Color onPrimary;
  final Color primaryContainer;
  final Color onPrimaryContainer;

  /// App background.
  final Color paper;

  /// Card and sheet surface.
  final Color card;

  /// Main text colour.
  final Color ink;

  /// Hairlines and borders.
  final Color outline;

  /// Gradient stops of the dark "hero" panels (orders summary, order header,
  /// sign-in). Both are dark enough for light text in either mode.
  final Color heroA;
  final Color heroB;

  /// Bright accent used on hero panels and for highlights.
  final Color glint;
}

/// A selectable look for the whole app: a seed hue plus hand-tuned light and
/// dark tones. Status colours are not part of it, so "Ready" always reads the
/// same whichever theme is on.
class AppPalette {
  const AppPalette({
    required this.id,
    required this.name,
    required this.tagline,
    required this.seed,
    required this.light,
    required this.dark,
  });

  /// Stored in settings. Never change an id once shipped.
  final String id;
  final String name;
  final String tagline;
  final Color seed;
  final PaletteTones light;
  final PaletteTones dark;

  PaletteTones tones(Brightness b) => b == Brightness.dark ? dark : light;
}

const _teal = AppPalette(
  id: 'teal',
  name: 'Lens Teal',
  tagline: 'Calm and clinical',
  seed: Color(0xFF0E5E58),
  light: PaletteTones(
    primary: Color(0xFF0E5E58),
    onPrimary: Color(0xFFFFFFFF),
    primaryContainer: Color(0xFFD3EDE7),
    onPrimaryContainer: Color(0xFF0A3F3B),
    paper: Color(0xFFF4F1EA),
    card: Color(0xFFFFFFFF),
    ink: Color(0xFF10201E),
    outline: Color(0xFFE3DED2),
    heroA: Color(0xFF0B2A28),
    heroB: Color(0xFF14524B),
    glint: Color(0xFF8CF0DA),
  ),
  dark: PaletteTones(
    primary: Color(0xFF5FD3C0),
    onPrimary: Color(0xFF052B27),
    primaryContainer: Color(0xFF14403B),
    onPrimaryContainer: Color(0xFFBFEFE6),
    paper: Color(0xFF0B1110),
    card: Color(0xFF131B1A),
    ink: Color(0xFFE8F0EE),
    outline: Color(0xFF243332),
    heroA: Color(0xFF0E2F2C),
    heroB: Color(0xFF17594F),
    glint: Color(0xFF8CF0DA),
  ),
);

const _indigo = AppPalette(
  id: 'indigo',
  name: 'Midnight Indigo',
  tagline: 'Deep and focused',
  seed: Color(0xFF4338CA),
  light: PaletteTones(
    primary: Color(0xFF4338CA),
    onPrimary: Color(0xFFFFFFFF),
    primaryContainer: Color(0xFFE0E1FA),
    onPrimaryContainer: Color(0xFF1E1A6B),
    paper: Color(0xFFF2F2F8),
    card: Color(0xFFFFFFFF),
    ink: Color(0xFF12132B),
    outline: Color(0xFFDEDFEC),
    heroA: Color(0xFF14153F),
    heroB: Color(0xFF3A35B8),
    glint: Color(0xFFB3BDFF),
  ),
  dark: PaletteTones(
    primary: Color(0xFFA5B0FF),
    onPrimary: Color(0xFF14154A),
    primaryContainer: Color(0xFF2A2C73),
    onPrimaryContainer: Color(0xFFDADDFF),
    paper: Color(0xFF0D0E1A),
    card: Color(0xFF151729),
    ink: Color(0xFFE9EAF8),
    outline: Color(0xFF26283F),
    heroA: Color(0xFF181A55),
    heroB: Color(0xFF3F3BC4),
    glint: Color(0xFFB3BDFF),
  ),
);

const _terracotta = AppPalette(
  id: 'terracotta',
  name: 'Terracotta',
  tagline: 'Warm and handmade',
  seed: Color(0xFFB4492A),
  light: PaletteTones(
    primary: Color(0xFFB4492A),
    onPrimary: Color(0xFFFFFFFF),
    primaryContainer: Color(0xFFF8DDD2),
    onPrimaryContainer: Color(0xFF5C1E0D),
    paper: Color(0xFFF7F0E8),
    card: Color(0xFFFFFDFA),
    ink: Color(0xFF2A1812),
    outline: Color(0xFFE8DCCF),
    heroA: Color(0xFF3A1A10),
    heroB: Color(0xFF9A3E22),
    glint: Color(0xFFFFC9A8),
  ),
  dark: PaletteTones(
    primary: Color(0xFFF0906E),
    onPrimary: Color(0xFF3B1204),
    primaryContainer: Color(0xFF5A2514),
    onPrimaryContainer: Color(0xFFFFDCCD),
    paper: Color(0xFF130E0B),
    card: Color(0xFF1C1512),
    ink: Color(0xFFF3E9E2),
    outline: Color(0xFF33261F),
    heroA: Color(0xFF3A1A10),
    heroB: Color(0xFFA4482A),
    glint: Color(0xFFFFC9A8),
  ),
);

const _plum = AppPalette(
  id: 'plum',
  name: 'Plum',
  tagline: 'Rich and boutique',
  seed: Color(0xFF9D2F6B),
  light: PaletteTones(
    primary: Color(0xFF9D2F6B),
    onPrimary: Color(0xFFFFFFFF),
    primaryContainer: Color(0xFFF7DCEB),
    onPrimaryContainer: Color(0xFF5A1240),
    paper: Color(0xFFF6F0F3),
    card: Color(0xFFFFFFFF),
    ink: Color(0xFF25131E),
    outline: Color(0xFFE7DBE2),
    heroA: Color(0xFF2D0F22),
    heroB: Color(0xFF8A2B62),
    glint: Color(0xFFFFB8E0),
  ),
  dark: PaletteTones(
    primary: Color(0xFFF2A0CD),
    onPrimary: Color(0xFF4A0F33),
    primaryContainer: Color(0xFF6B1F4D),
    onPrimaryContainer: Color(0xFFFFD9EC),
    paper: Color(0xFF120B0F),
    card: Color(0xFF1B1217),
    ink: Color(0xFFF5E9F0),
    outline: Color(0xFF33222C),
    heroA: Color(0xFF3A1230),
    heroB: Color(0xFF94306A),
    glint: Color(0xFFFFB8E0),
  ),
);

const _graphite = AppPalette(
  id: 'graphite',
  name: 'Graphite',
  tagline: 'Monochrome with a spark',
  seed: Color(0xFF1F2937),
  light: PaletteTones(
    primary: Color(0xFF1F2937),
    onPrimary: Color(0xFFFFFFFF),
    primaryContainer: Color(0xFFE4E7EB),
    onPrimaryContainer: Color(0xFF111827),
    paper: Color(0xFFF3F4F5),
    card: Color(0xFFFFFFFF),
    ink: Color(0xFF111418),
    outline: Color(0xFFDEE1E4),
    heroA: Color(0xFF0E1114),
    heroB: Color(0xFF2B333B),
    glint: Color(0xFFC6F432),
  ),
  dark: PaletteTones(
    primary: Color(0xFFC6F432),
    onPrimary: Color(0xFF1B2400),
    primaryContainer: Color(0xFF313B0A),
    onPrimaryContainer: Color(0xFFE4FA9B),
    paper: Color(0xFF0C0E10),
    card: Color(0xFF14181B),
    ink: Color(0xFFECEFF1),
    outline: Color(0xFF262B30),
    heroA: Color(0xFF12161A),
    heroB: Color(0xFF2E373F),
    glint: Color(0xFFC6F432),
  ),
);

const _sage = AppPalette(
  id: 'sage',
  name: 'Sage',
  tagline: 'Soft and natural',
  seed: Color(0xFF3F6B3A),
  light: PaletteTones(
    primary: Color(0xFF3F6B3A),
    onPrimary: Color(0xFFFFFFFF),
    primaryContainer: Color(0xFFDCEBD6),
    onPrimaryContainer: Color(0xFF1E3A1A),
    paper: Color(0xFFF2F3EC),
    card: Color(0xFFFFFFFF),
    ink: Color(0xFF17211A),
    outline: Color(0xFFE0E3D6),
    heroA: Color(0xFF15281A),
    heroB: Color(0xFF3E6B3B),
    glint: Color(0xFFC9F2A6),
  ),
  dark: PaletteTones(
    primary: Color(0xFF9BD68F),
    onPrimary: Color(0xFF10280C),
    primaryContainer: Color(0xFF2A4A26),
    onPrimaryContainer: Color(0xFFD3F2CC),
    paper: Color(0xFF0C110D),
    card: Color(0xFF131A14),
    ink: Color(0xFFE8F0E9),
    outline: Color(0xFF243026),
    heroA: Color(0xFF183020),
    heroB: Color(0xFF477A42),
    glint: Color(0xFFC9F2A6),
  ),
);

/// Every selectable theme. The first is the default.
const appPalettes = [_teal, _indigo, _terracotta, _plum, _graphite, _sage];

/// The palette stored under [id], or the default if it is unknown (for
/// example after a theme was removed).
AppPalette paletteById(String? id) =>
    appPalettes.firstWhere((p) => p.id == id, orElse: () => appPalettes.first);
