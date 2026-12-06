import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../theme.dart';

/// The brand mark: a pair of spectacle lenses joined by a bridge, with a
/// glint on each lens. Drawn, so it stays sharp at any size and takes any
/// colour.
class LensMark extends StatelessWidget {
  const LensMark({super.key, this.width = 64, this.color, this.glint});

  /// The mark is `width` wide and `width * 0.56` tall.
  final double width;
  final Color? color;
  final Color? glint;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return CustomPaint(
      size: Size(width, width * 0.56),
      painter: _LensMarkPainter(
        color: color ?? scheme.primary,
        glint: glint ?? context.oc.glint,
      ),
    );
  }
}

class _LensMarkPainter extends CustomPainter {
  _LensMarkPainter({required this.color, required this.glint});
  final Color color;
  final Color glint;

  @override
  void paint(Canvas canvas, Size size) {
    final h = size.height;
    final stroke = h * 0.11;
    final r = h / 2 - stroke / 2;
    final left = Offset(r + stroke / 2, h / 2);
    final right = Offset(size.width - r - stroke / 2, h / 2);

    final lensFill = Paint()
      ..shader = RadialGradient(
        center: const Alignment(-0.4, -0.5),
        colors: [color.withValues(alpha: 0.22), color.withValues(alpha: 0.04)],
      ).createShader(Rect.fromCircle(center: left, radius: r));
    final ring = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round;

    for (final c in [left, right]) {
      canvas.drawCircle(c, r, lensFill);
      canvas.drawCircle(c, r, ring);
    }

    // Bridge between the lenses.
    final bridge = Path()
      ..moveTo(left.dx + r * math.cos(-0.62), left.dy + r * math.sin(-0.62))
      ..quadraticBezierTo(
        size.width / 2,
        h * 0.12,
        right.dx - r * math.cos(-0.62),
        right.dy + r * math.sin(-0.62),
      );
    canvas.drawPath(bridge, ring);

    // Glints: a short bright arc on the upper left of each lens.
    final glintPaint = Paint()
      ..color = glint
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke * 0.7
      ..strokeCap = StrokeCap.round;
    for (final c in [left, right]) {
      canvas.drawArc(
        Rect.fromCircle(center: c, radius: r * 0.62),
        math.pi * 1.08,
        math.pi * 0.34,
        false,
        glintPaint,
      );
    }
  }

  @override
  bool shouldRepaint(_LensMarkPainter old) =>
      old.color != color || old.glint != glint;
}

/// Concentric rings, like the rings of a lens measured on a lensmeter. Faint
/// texture for hero panels and empty states.
class LensRings extends StatelessWidget {
  const LensRings({
    super.key,
    required this.color,
    this.center = Alignment.topRight,
    this.spacing = 34,
    this.rings = 9,
  });

  final Color color;
  final Alignment center;
  final double spacing;
  final int rings;

  @override
  Widget build(BuildContext context) => IgnorePointer(
    child: CustomPaint(
      painter: _RingsPainter(color, center, spacing, rings),
      size: Size.infinite,
    ),
  );
}

class _RingsPainter extends CustomPainter {
  _RingsPainter(this.color, this.center, this.spacing, this.rings);
  final Color color;
  final Alignment center;
  final double spacing;
  final int rings;

  @override
  void paint(Canvas canvas, Size size) {
    final c = center.alongSize(size);
    for (var i = 1; i <= rings; i++) {
      final fade = 1 - i / (rings + 1);
      final paint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = i % 3 == 0 ? 1.6 : 1
        ..color = color.withValues(alpha: 0.05 + 0.14 * fade);
      canvas.drawCircle(c, spacing * i + spacing * 0.6, paint);
    }
    // One bright arc, as if light is catching the lens edge.
    final arc = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 2.4
      ..color = color.withValues(alpha: 0.5);
    canvas.drawArc(
      Rect.fromCircle(center: c, radius: spacing * 3 + spacing * 0.6),
      math.pi * 0.62,
      math.pi * 0.28,
      false,
      arc,
    );
  }

  @override
  bool shouldRepaint(_RingsPainter old) =>
      old.color != color ||
      old.center != center ||
      old.spacing != spacing ||
      old.rings != rings;
}

/// A dark gradient panel with lens rings: the app's one loud surface. Text
/// on it should use [OpticalColors.onHero] and [OpticalColors.glint].
class HeroPanel extends StatelessWidget {
  const HeroPanel({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(22),
    this.radius = Radii.xl,
    this.ringsAt = Alignment.topRight,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final double radius;
  final Alignment ringsAt;

  @override
  Widget build(BuildContext context) {
    final oc = context.oc;
    return DecoratedBox(
      decoration: ShapeDecoration(
        gradient: oc.heroGradient,
        shape: squircle(radius),
        shadows: [
          BoxShadow(
            color: oc.heroB.withValues(alpha: 0.28),
            blurRadius: 28,
            offset: const Offset(0, 14),
          ),
        ],
      ),
      child: ClipPath(
        clipper: ShapeBorderClipper(shape: squircle(radius)),
        child: Stack(
          children: [
            Positioned.fill(
              child: LensRings(color: oc.glint, center: ringsAt),
            ),
            Padding(padding: padding, child: child),
          ],
        ),
      ),
    );
  }
}
