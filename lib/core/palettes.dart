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

const _ocean = AppPalette(
  id: 'ocean',
  name: 'Ocean',
  tagline: 'Clear and open',
  seed: Color(0xFF1B6A94),
  light: PaletteTones(
    primary: Color(0xFF1B6A94),
    onPrimary: Color(0xFFFFFFFF),
    primaryContainer: Color(0xFFD2E8F4),
    onPrimaryContainer: Color(0xFF0C3A52),
    paper: Color(0xFFEEF3F6),
    card: Color(0xFFFFFFFF),
    ink: Color(0xFF121C22),
    outline: Color(0xFFD9E3E9),
    heroA: Color(0xFF0F2A3B),
    heroB: Color(0xFF1F6A94),
    glint: Color(0xFF8FE0FF),
  ),
  dark: PaletteTones(
    primary: Color(0xFF8CCBEE),
    onPrimary: Color(0xFF072B40),
    primaryContainer: Color(0xFF1F4A66),
    onPrimaryContainer: Color(0xFFD0EAF8),
    paper: Color(0xFF0B1115),
    card: Color(0xFF111A20),
    ink: Color(0xFFE6EFF4),
    outline: Color(0xFF22313A),
    heroA: Color(0xFF11304A),
    heroB: Color(0xFF1F6A94),
    glint: Color(0xFF8FE0FF),
  ),
);

const _ruby = AppPalette(
  id: 'ruby',
  name: 'Ruby',
  tagline: 'Bold and warm',
  seed: Color(0xFF9B2C3F),
  light: PaletteTones(
    primary: Color(0xFF9B2C3F),
    onPrimary: Color(0xFFFFFFFF),
    primaryContainer: Color(0xFFF6D9DD),
    onPrimaryContainer: Color(0xFF5A1020),
    paper: Color(0xFFF6F0F0),
    card: Color(0xFFFFFFFF),
    ink: Color(0xFF241416),
    outline: Color(0xFFE9DADC),
    heroA: Color(0xFF3A0F1A),
    heroB: Color(0xFF9B2C3F),
    glint: Color(0xFFFFA8B4),
  ),
  dark: PaletteTones(
    primary: Color(0xFFF2A0AC),
    onPrimary: Color(0xFF4A0E1A),
    primaryContainer: Color(0xFF6A2030),
    onPrimaryContainer: Color(0xFFF8D8DC),
    paper: Color(0xFF140B0C),
    card: Color(0xFF1C1112),
    ink: Color(0xFFF3E8E9),
    outline: Color(0xFF36232A),
    heroA: Color(0xFF3A0F1A),
    heroB: Color(0xFF9B2C3F),
    glint: Color(0xFFFFA8B4),
  ),
);

const _amber = AppPalette(
  id: 'amber',
  name: 'Amber',
  tagline: 'Golden and friendly',
  seed: Color(0xFF8A5A00),
  light: PaletteTones(
    primary: Color(0xFF8A5A00),
    onPrimary: Color(0xFFFFFFFF),
    primaryContainer: Color(0xFFF8E4B8),
    onPrimaryContainer: Color(0xFF4A3000),
    paper: Color(0xFFF7F2E6),
    card: Color(0xFFFFFFFF),
    ink: Color(0xFF22190A),
    outline: Color(0xFFEADFC6),
    heroA: Color(0xFF3A2700),
    heroB: Color(0xFF8A5A00),
    glint: Color(0xFFFFD866),
  ),
  dark: PaletteTones(
    primary: Color(0xFFF2C04D),
    onPrimary: Color(0xFF3A2600),
    primaryContainer: Color(0xFF5E4208),
    onPrimaryContainer: Color(0xFFFBE7B5),
    paper: Color(0xFF120E06),
    card: Color(0xFF1A150B),
    ink: Color(0xFFF4ECD8),
    outline: Color(0xFF332A15),
    heroA: Color(0xFF3A2700),
    heroB: Color(0xFF8A5A00),
    glint: Color(0xFFFFD866),
  ),
);

const _mocha = AppPalette(
  id: 'mocha',
  name: 'Mocha',
  tagline: 'Rich and earthy',
  seed: Color(0xFF6F4E37),
  light: PaletteTones(
    primary: Color(0xFF6F4E37),
    onPrimary: Color(0xFFFFFFFF),
    primaryContainer: Color(0xFFEBDDD2),
    onPrimaryContainer: Color(0xFF3A261A),
    paper: Color(0xFFF5F0EB),
    card: Color(0xFFFFFFFF),
    ink: Color(0xFF20160F),
    outline: Color(0xFFE6DACF),
    heroA: Color(0xFF2B1D14),
    heroB: Color(0xFF6F4E37),
    glint: Color(0xFFF2C9A0),
  ),
  dark: PaletteTones(
    primary: Color(0xFFD9B79A),
    onPrimary: Color(0xFF33200F),
    primaryContainer: Color(0xFF55392A),
    onPrimaryContainer: Color(0xFFF1E0D2),
    paper: Color(0xFF110D0A),
    card: Color(0xFF19130F),
    ink: Color(0xFFF1E9E2),
    outline: Color(0xFF30251D),
    heroA: Color(0xFF2B1D14),
    heroB: Color(0xFF6F4E37),
    glint: Color(0xFFF2C9A0),
  ),
);

/// Every selectable theme. The first is the default.
const appPalettes = [
  _teal,
  _indigo,
  _terracotta,
  _plum,
  _graphite,
  _sage,
  _ocean,
  _ruby,
  _amber,
  _mocha,
];

/// The palette stored under [id], or the default if it is unknown (for
/// example after a theme was removed).
AppPalette paletteById(String? id) =>
    appPalettes.firstWhere((p) => p.id == id, orElse: () => appPalettes.first);
