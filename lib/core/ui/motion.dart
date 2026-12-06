import 'dart:async';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../config.dart';
import '../theme.dart';

/// Whether the system asks for less motion. Every animation should check it.
bool reduceMotion(BuildContext context) =>
    MediaQuery.maybeDisableAnimationsOf(context) ?? false;

/// Fades and lifts its child in once, after a delay that grows with [index].
/// Only the first [Timings.staggerRows] rows animate: later ones are usually
/// off screen, or scrolling into view, where a delayed fade just shows a blank
/// gap and costs an animation controller per row. Skipped when the system asks
/// for reduced motion.
class FadeSlideIn extends StatefulWidget {
  const FadeSlideIn({
    super.key,
    required this.child,
    this.index = 0,
    this.offset = 14,
  });

  final Widget child;
  final int index;
  final double offset;

  @override
  State<FadeSlideIn> createState() => _FadeSlideInState();
}

class _FadeSlideInState extends State<FadeSlideIn>
    with SingleTickerProviderStateMixin {
  AnimationController? _c;
  Animation<double>? _t;

  @override
  void initState() {
    super.initState();
    if (widget.index >= Timings.staggerRows) return;
    final delay = widget.index * Timings.stagger.inMilliseconds;
    final duration = Timings.enter.inMilliseconds;
    final c = AnimationController(
      vsync: this,
      duration: Duration(milliseconds: delay + duration),
    );
    _c = c;
    _t = CurvedAnimation(
      parent: c,
      curve: Interval(
        delay / (delay + duration),
        1,
        curve: Curves.easeOutCubic,
      ),
    );
    c.forward();
  }

  @override
  void dispose() {
    _c?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = _t;
    if (t == null || reduceMotion(context)) return widget.child;
    return AnimatedBuilder(
      animation: t,
      child: widget.child,
      builder: (_, child) => t.isCompleted
          ? child!
          : Opacity(
              opacity: t.value,
              child: Transform.translate(
                offset: Offset(0, (1 - t.value) * widget.offset),
                child: child,
              ),
            ),
    );
  }
}

/// A tappable surface with tactile feedback: it shrinks slightly while
/// pressed, brightens on hover and shows a focus ring for keyboard users.
/// Prefer it to `InkWell` on custom-shaped cards.
class Pressable extends StatefulWidget {
  const Pressable({
    super.key,
    required this.onTap,
    required this.child,
    this.radius = Radii.large,
    this.semanticLabel,
    this.shrinkOnPress = true,
  });

  final VoidCallback? onTap;
  final Widget child;
  final double radius;
  final String? semanticLabel;

  /// Shrink slightly while pressed. Turn off for full-width rows.
  final bool shrinkOnPress;

  @override
  State<Pressable> createState() => _PressableState();
}

class _PressableState extends State<Pressable> {
  bool _down = false;
  bool _hover = false;
  bool _focus = false;

  void _activate() {
    unawaited(HapticFeedback.selectionClick());
    widget.onTap?.call();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final enabled = widget.onTap != null;
    final reduce = reduceMotion(context);
    return Semantics(
      button: true,
      enabled: enabled,
      label: widget.semanticLabel,
      child: FocusableActionDetector(
        enabled: enabled,
        mouseCursor: enabled
            ? SystemMouseCursors.click
            : SystemMouseCursors.basic,
        onShowHoverHighlight: (v) => setState(() => _hover = v),
        onShowFocusHighlight: (v) => setState(() => _focus = v),
        actions: {
          ActivateIntent: CallbackAction<ActivateIntent>(
            onInvoke: (_) {
              _activate();
              return null;
            },
          ),
        },
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTapDown: enabled ? (_) => setState(() => _down = true) : null,
          onTapUp: enabled ? (_) => setState(() => _down = false) : null,
          onTapCancel: enabled ? () => setState(() => _down = false) : null,
          onTap: enabled ? _activate : null,
          child: AnimatedScale(
            scale: _down && !reduce && widget.shrinkOnPress ? 0.982 : 1,
            duration: Timings.press,
            curve: Curves.easeOut,
            child: Stack(
              children: [
                widget.child,
                Positioned.fill(
                  child: IgnorePointer(
                    child: AnimatedContainer(
                      duration: Timings.hover,
                      decoration: ShapeDecoration(
                        shape: squircle(
                          widget.radius,
                          side: BorderSide(
                            color: _focus ? scheme.primary : Colors.transparent,
                            width: 2,
                          ),
                        ),
                        color: _down
                            ? scheme.onSurface.withValues(alpha: 0.06)
                            : _hover
                            ? scheme.onSurface.withValues(alpha: 0.035)
                            : Colors.transparent,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Counts up to [value] the first time it shows, and glides to each new
/// value afterwards.
class CountUp extends StatelessWidget {
  const CountUp({
    super.key,
    required this.value,
    required this.format,
    this.style,
    this.duration = Timings.count,
  });

  final int value;
  final String Function(int) format;
  final TextStyle? style;
  final Duration duration;

  @override
  Widget build(BuildContext context) {
    Widget text(int v) => Text(
      format(v),
      style: (style ?? const TextStyle()).copyWith(
        fontFeatures: tabularFigures,
      ),
    );
    if (reduceMotion(context)) return text(value);
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: value.toDouble()),
      duration: duration,
      curve: Curves.easeOutCubic,
      builder: (_, v, _) => text(v.round()),
    );
  }
}

/// A grey placeholder block with a light sweeping across it.
class Skeleton extends StatefulWidget {
  const Skeleton({super.key, this.height = 16, this.width, this.radius = 10});

  final double height;
  final double? width;
  final double radius;

  @override
  State<Skeleton> createState() => _SkeletonState();
}

class _SkeletonState extends State<Skeleton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: Timings.shimmer,
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (reduceMotion(context)) {
      _c.stop();
    } else if (!_c.isAnimating) {
      _c.repeat();
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final base = scheme.surfaceContainerHigh;
    final shine = scheme.surfaceContainerLowest.withValues(alpha: 0.7);
    return AnimatedBuilder(
      animation: _c,
      builder: (_, _) => Container(
        width: widget.width,
        height: widget.height,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(widget.radius),
          gradient: LinearGradient(
            begin: Alignment(-1.5 + _c.value * 3, 0),
            end: Alignment(-0.5 + _c.value * 3, 0),
            colors: [base, shine, base],
          ),
        ),
      ),
    );
  }
}
