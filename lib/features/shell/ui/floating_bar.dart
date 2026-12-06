import 'dart:ui' show ImageFilter;

import 'package:material_ui/material_ui.dart';

import '../../../core/core.dart';
import 'nav_destination.dart';

/// The phone's floating tab bar.
class FloatingBar extends StatelessWidget {
  const FloatingBar({
    super.key,
    required this.destinations,
    required this.current,
    required this.onSelected,
  });

  final List<NavDestination> destinations;
  final int current;
  final void Function(int branch) onSelected;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final dark = Theme.of(context).brightness == Brightness.dark;
    return SafeArea(
      minimum: const EdgeInsets.fromLTRB(14, 0, 14, 10),
      child: DecoratedBox(
        decoration: ShapeDecoration(
          shape: squircle(Radii.xl),
          shadows: [
            BoxShadow(
              color: Colors.black.withValues(alpha: dark ? 0.5 : 0.14),
              blurRadius: 28,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: ClipPath(
          clipper: ShapeBorderClipper(shape: squircle(Radii.xl)),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
            child: Container(
              height: Sizes.floatingBarHeight,
              padding: const EdgeInsets.symmetric(horizontal: 8),
              decoration: ShapeDecoration(
                color: scheme.surfaceContainerLowest.withValues(alpha: 0.86),
                shape: squircle(
                  Radii.xl,
                  side: BorderSide(color: scheme.outlineVariant),
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  for (final d in destinations)
                    BarItem(
                      destination: d,
                      selected: d.branch == current,
                      onTap: () => onSelected(d.branch),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class BarItem extends StatelessWidget {
  const BarItem({
    super.key,
    required this.destination,
    required this.selected,
    required this.onTap,
  });

  final NavDestination destination;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Semantics(
      button: true,
      selected: selected,
      label: destination.label,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: AnimatedContainer(
          duration: Timings.base,
          curve: Curves.easeOutCubic,
          height: 48,
          padding: EdgeInsets.symmetric(horizontal: selected ? 16 : 14),
          decoration: ShapeDecoration(
            color: selected ? scheme.primary : Colors.transparent,
            shape: squircle(Radii.large),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                selected ? destination.selectedIcon : destination.icon,
                size: 24,
                color: selected ? scheme.onPrimary : scheme.onSurfaceVariant,
              ),
              AnimatedSize(
                duration: Timings.base,
                curve: Curves.easeOutCubic,
                child: selected
                    ? Padding(
                        padding: const EdgeInsets.only(left: 8),
                        child: Text(
                          destination.label,
                          maxLines: 1,
                          style: Theme.of(context).textTheme.labelLarge
                              ?.copyWith(
                                color: scheme.onPrimary,
                                fontWeight: FontWeight.w700,
                              ),
                        ),
                      )
                    : const SizedBox.shrink(),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
