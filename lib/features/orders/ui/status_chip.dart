import 'package:material_ui/material_ui.dart';

import '../../../core/core.dart';

/// The order's status as a tinted pill. Pass [onDark] on the hero gradient.
class StatusChip extends StatelessWidget {
  const StatusChip(this.status, {super.key, this.onDark = false});
  final OrderStatus status;
  final bool onDark;

  @override
  Widget build(BuildContext context) {
    final oc = context.oc;
    final tone = oc.tone(status);
    return _Pill(
      label: status.label,
      background: onDark ? Colors.white.withValues(alpha: 0.14) : tone.bg,
      foreground: onDark ? oc.onHero : tone.fg,
      dot: onDark ? oc.glint : tone.fg,
    );
  }
}

class OverdueBadge extends StatelessWidget {
  const OverdueBadge({super.key});

  @override
  Widget build(BuildContext context) {
    final s = Theme.of(context).colorScheme;
    return _Pill(
      label: 'Overdue',
      background: s.error,
      foreground: s.onError,
      icon: Icons.schedule_rounded,
    );
  }
}

class _Pill extends StatelessWidget {
  const _Pill({
    required this.label,
    required this.background,
    required this.foreground,
    this.dot,
    this.icon,
  });
  final Color? dot;
  final IconData? icon;
  final String label;
  final Color background;
  final Color foreground;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
    decoration: ShapeDecoration(
      color: background,
      shape: const StadiumBorder(),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      spacing: 6,
      children: [
        if (dot != null)
          Container(
            width: 7,
            height: 7,
            decoration: BoxDecoration(color: dot, shape: BoxShape.circle),
          ),
        if (icon != null) Icon(icon, size: 13, color: foreground),
        Text(
          label,
          style: Theme.of(context).textTheme.labelMedium?.copyWith(
            color: foreground,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.1,
          ),
        ),
      ],
    ),
  );
}
