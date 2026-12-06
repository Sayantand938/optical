import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../theme.dart';

/// The brand mark: pixel-art spectacles, a bridge of two stepped lenses with
/// a temple arm each side and a diagonal run of glare squares on each lens.
/// Drawn, so it stays sharp at any size and takes any colour. The glare is
/// cut out of the frame, so it shows whatever is behind the mark.
class LensMark extends StatelessWidget {
  const LensMark({super.key, this.width = 64, this.color});

  /// The mark is `width` wide and `width / 2` tall.
  final double width;
  final Color? color;

  @override
  Widget build(BuildContext context) => CustomPaint(
    size: Size(width, width * _LensMarkPainter.height / _LensMarkPainter.width),
    painter: _LensMarkPainter(
      color: color ?? Theme.of(context).colorScheme.primary,
    ),
  );
}

class _LensMarkPainter extends CustomPainter {
  _LensMarkPainter({required this.color});
  final Color color;

  /// The artwork's own grid; everything below is in these units.
  static const width = 240.0;
  static const height = 120.0;

  /// Each temple arm and the lenses, as (x, y) corners of a closed shape. The
  /// right arm mirrors the left one.
  static const _leftArm = [
    (14.0, 54.0), (78.0, 24.0), (106.0, 24.0), (106.0, 38.0), //
    (98.0, 38.0), (98.0, 32.0), (80.0, 32.0), (24.0, 54.0),
  ];
  static const _lenses = [
    (12.0, 52.0), (228.0, 52.0), (228.0, 68.0), (220.0, 68.0), //
    (220.0, 78.0), (212.0, 78.0), (212.0, 88.0), (202.0, 88.0),
    (202.0, 96.0), (154.0, 96.0), (154.0, 88.0), (144.0, 88.0),
    (144.0, 78.0), (136.0, 78.0), (136.0, 62.0), (104.0, 62.0),
    (104.0, 78.0), (96.0, 78.0), (96.0, 88.0), (86.0, 88.0),
    (86.0, 96.0), (38.0, 96.0), (38.0, 88.0), (28.0, 88.0),
    (28.0, 78.0), (20.0, 78.0), (20.0, 68.0), (12.0, 68.0),
  ];

  /// Top-left corners of the 9 x 9 glare squares.
  static const _glare = [
    (38.0, 61.0), (47.0, 70.0), (56.0, 79.0), //
    (148.0, 61.0), (157.0, 70.0), (166.0, 79.0),
  ];
  static const _glareSize = 9.0;

  static Path _shape(List<(double, double)> points, {bool mirror = false}) {
    final path = Path();
    for (var i = 0; i < points.length; i++) {
      final (x, y) = points[i];
      final px = mirror ? width - x : x;
      i == 0 ? path.moveTo(px, y) : path.lineTo(px, y);
    }
    return path..close();
  }

  @override
  void paint(Canvas canvas, Size size) {
    canvas.saveLayer(Offset.zero & size, Paint());
    canvas.scale(size.width / width, size.height / height);

    final fill = Paint()..color = color;
    Paint stroke(double w) => Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = w
      ..strokeJoin = StrokeJoin.round
      ..strokeCap = StrokeCap.round;

    for (final arm in [_shape(_leftArm), _shape(_leftArm, mirror: true)]) {
      canvas.drawPath(arm, fill);
      canvas.drawPath(arm, stroke(5));
    }
    final lenses = _shape(_lenses);
    canvas.drawPath(lenses, fill);
    canvas.drawPath(lenses, stroke(4));

    final hole = Paint()..blendMode = BlendMode.clear;
    for (final (x, y) in _glare) {
      canvas.drawRect(Rect.fromLTWH(x, y, _glareSize, _glareSize), hole);
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_LensMarkPainter old) => old.color != color;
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
