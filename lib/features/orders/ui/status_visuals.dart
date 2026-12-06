import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../../core/core.dart';
import '../../../core/ui/ui.dart';
import '../domain/order_rules.dart';

/// How far along the normal path a status is, from 0 to 1. Cancelled is 0.
double statusProgress(OrderStatus s) {
  final i = OrderRules.chain.indexOf(s);
  return i < 0 ? 0 : (i + 1) / OrderRules.chain.length;
}

/// A customer's initial inside a ring that fills as the order moves from
/// Ordered to Delivered.
class StatusRingAvatar extends StatelessWidget {
  const StatusRingAvatar({
    super.key,
    required this.name,
    required this.status,
    this.size = 56,
  });

  final String name;
  final OrderStatus status;
  final double size;

  @override
  Widget build(BuildContext context) {
    final tone = context.oc.tone(status);
    final track = Theme.of(context).colorScheme.outlineVariant;
    final target = statusProgress(status);
    return SizedBox.square(
      dimension: size,
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: reduceMotion(context) ? target : 0, end: target),
        duration: Timings.ring,
        curve: Curves.easeOutCubic,
        builder: (_, v, child) => CustomPaint(
          painter: _RingPainter(progress: v, color: tone.fg, track: track),
          child: child,
        ),
        child: Center(child: InitialAvatar(name, radius: size * 0.33)),
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  _RingPainter({
    required this.progress,
    required this.color,
    required this.track,
  });
  final double progress;
  final Color color;
  final Color track;

  @override
  void paint(Canvas canvas, Size size) {
    const stroke = 3.5;
    final rect = Offset.zero & size;
    final arcRect = rect.deflate(stroke / 2);
    canvas.drawArc(
      arcRect,
      0,
      math.pi * 2,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke
        ..color = track,
    );
    if (progress > 0) {
      canvas.drawArc(
        arcRect,
        -math.pi / 2,
        math.pi * 2 * progress,
        false,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.round
          ..strokeWidth = stroke
          ..color = color,
      );
    }
  }

  @override
  bool shouldRepaint(_RingPainter old) =>
      old.progress != progress || old.color != color || old.track != track;
}

/// The four stages of an order on one line, filled up to the current one.
/// A cancelled order shows the line struck through.
class StatusTrack extends StatelessWidget {
  const StatusTrack({super.key, required this.status, this.onDark = false});
  final OrderStatus status;
  final bool onDark;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final oc = context.oc;
    const chain = OrderRules.chain;
    final cancelled = status == OrderStatus.cancelled;
    final current = chain.indexOf(status);
    final active = onDark ? oc.glint : theme.colorScheme.primary;
    final idle = onDark
        ? Colors.white.withValues(alpha: 0.22)
        : theme.colorScheme.outlineVariant;
    final labelColor = onDark ? oc.onHero : theme.colorScheme.onSurface;
    final mutedLabel = onDark
        ? oc.onHero.withValues(alpha: 0.55)
        : theme.colorScheme.onSurfaceVariant;
    final target = cancelled ? 0.0 : current.toDouble();

    return Column(
      children: [
        SizedBox(
          height: 28,
          child: TweenAnimationBuilder<double>(
            tween: Tween(
              begin: reduceMotion(context) ? target : 0,
              end: target,
            ),
            duration: Timings.track,
            curve: Curves.easeOutCubic,
            builder: (_, v, _) => CustomPaint(
              size: const Size(double.infinity, 28),
              painter: _TrackPainter(
                stages: chain.length,
                reached: v,
                active: active,
                idle: idle,
                background: onDark
                    ? oc.heroB
                    : theme.colorScheme.surfaceContainerLowest,
                struck: cancelled ? theme.colorScheme.error : null,
              ),
            ),
          ),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            for (var i = 0; i < chain.length; i++)
              Expanded(
                child: Text(
                  chain[i].label,
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  style: theme.textTheme.labelSmall?.copyWith(
                    fontWeight: i == current && !cancelled
                        ? FontWeight.w800
                        : FontWeight.w500,
                    color: i <= current && !cancelled ? labelColor : mutedLabel,
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }
}

class _TrackPainter extends CustomPainter {
  _TrackPainter({
    required this.stages,
    required this.reached,
    required this.active,
    required this.idle,
    required this.background,
    required this.struck,
  });

  final int stages;
  final double reached; // 0..stages-1, fractional while animating
  final Color active;
  final Color idle;
  final Color background;
  final Color? struck;

  @override
  void paint(Canvas canvas, Size size) {
    final cy = size.height / 2;
    double x(int i) => size.width * (i + 0.5) / stages;

    final line = Paint()
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    canvas.drawLine(
      Offset(x(0), cy),
      Offset(x(stages - 1), cy),
      line..color = idle,
    );
    if (struck == null && reached > 0) {
      canvas.drawLine(
        Offset(x(0), cy),
        Offset(x(0) + (x(stages - 1) - x(0)) * reached / (stages - 1), cy),
        line..color = active,
      );
    }

    for (var i = 0; i < stages; i++) {
      final done = struck == null && reached >= i - 0.001;
      final isCurrent = struck == null && (reached - i).abs() < 0.5 && done;
      final c = Offset(x(i), cy);
      if (isCurrent) {
        canvas.drawCircle(
          c,
          12,
          Paint()..color = active.withValues(alpha: 0.2),
        );
      }
      canvas.drawCircle(c, done ? 7 : 6, Paint()..color = background);
      canvas.drawCircle(
        c,
        done ? 7 : 6,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.4
          ..color = done ? active : idle,
      );
      if (done) canvas.drawCircle(c, 3.2, Paint()..color = active);
    }

    if (struck != null) {
      canvas.drawLine(
        Offset(x(0) - 6, cy + 9),
        Offset(x(stages - 1) + 6, cy - 9),
        Paint()
          ..strokeWidth = 2.4
          ..strokeCap = StrokeCap.round
          ..color = struck!,
      );
    }
  }

  @override
  bool shouldRepaint(_TrackPainter old) =>
      old.reached != reached ||
      old.active != active ||
      old.idle != idle ||
      old.struck != struck ||
      old.background != background;
}

/// A rounded bar showing how much of the total has been paid.
class PaidBar extends StatelessWidget {
  const PaidBar({
    super.key,
    required this.fraction,
    this.onDark = false,
    this.height = 10,
  });
  final double fraction;
  final bool onDark;
  final double height;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final oc = context.oc;
    final target = fraction.clamp(0.0, 1.0);
    return ClipPath(
      clipper: const ShapeBorderClipper(shape: StadiumBorder()),
      child: Container(
        height: height,
        color: onDark
            ? Colors.white.withValues(alpha: 0.18)
            : scheme.surfaceContainerHigh,
        alignment: Alignment.centerLeft,
        child: TweenAnimationBuilder<double>(
          tween: Tween(begin: reduceMotion(context) ? target : 0, end: target),
          duration: Timings.fill,
          curve: Curves.easeOutCubic,
          builder: (_, v, _) => FractionallySizedBox(
            widthFactor: v,
            heightFactor: 1,
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: onDark
                      ? [oc.glint.withValues(alpha: 0.7), oc.glint]
                      : [scheme.primary.withValues(alpha: 0.7), scheme.primary],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Icon for how a payment was made.
IconData paymentMethodIcon(PaymentMethod m) => switch (m) {
  PaymentMethod.cash => Icons.payments_outlined,
  PaymentMethod.upi => Icons.qr_code_2_rounded,
  PaymentMethod.card => Icons.credit_card_rounded,
  PaymentMethod.bankTransfer => Icons.account_balance_outlined,
};
