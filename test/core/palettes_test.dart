import 'dart:math' as math;

import 'dart:ui' show Brightness, Color;

import 'package:flutter_test/flutter_test.dart';
import 'package:optical/core/core.dart';

double _luminance(Color c) {
  double ch(double v) =>
      v <= 0.03928 ? v / 12.92 : math.pow((v + 0.055) / 1.055, 2.4).toDouble();
  return 0.2126 * ch(c.r) + 0.7152 * ch(c.g) + 0.0722 * ch(c.b);
}

double contrast(Color a, Color b) {
  final la = _luminance(a), lb = _luminance(b);
  return (math.max(la, lb) + 0.05) / (math.min(la, lb) + 0.05);
}

void main() {
  test('there are ten themes with unique ids', () {
    expect(appPalettes, hasLength(10));
    expect(appPalettes.map((p) => p.id).toSet(), hasLength(10));
  });

  test('unknown or missing ids fall back to the default theme', () {
    expect(paletteById('nope'), appPalettes.first);
    expect(paletteById(null), appPalettes.first);
    expect(paletteById('plum').id, 'plum');
  });

  for (final p in appPalettes) {
    for (final b in Brightness.values) {
      final t = p.tones(b);
      group('${p.id} ${b.name}', () {
        test('text and buttons are readable (WCAG AA)', () {
          expect(contrast(t.ink, t.paper), greaterThanOrEqualTo(4.5));
          expect(contrast(t.ink, t.card), greaterThanOrEqualTo(4.5));
          expect(contrast(t.onPrimary, t.primary), greaterThanOrEqualTo(4.5));
          expect(
            contrast(t.onPrimaryContainer, t.primaryContainer),
            greaterThanOrEqualTo(4.5),
          );
          expect(
            contrast(buildTheme(b, p).colorScheme.onSurfaceVariant, t.paper),
            greaterThanOrEqualTo(4.5),
          );
        });

        test('light text on the hero gradient is readable', () {
          const onHero = Color(0xFFF4FBF9);
          expect(contrast(onHero, t.heroA), greaterThanOrEqualTo(4.5));
          expect(contrast(onHero, t.heroB), greaterThanOrEqualTo(4.5));
        });

        test('builds a theme carrying the extra colours', () {
          final theme = buildTheme(b, p);
          expect(theme.extension<OpticalColors>(), isNotNull);
          expect(theme.colorScheme.primary, t.primary);
        });
      });
    }
  }
}
