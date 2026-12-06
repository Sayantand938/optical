import 'package:material_ui/material_ui.dart';

import '../../../core/core.dart';
import '../../../core/ui/ui.dart';

/// The top of every step: a bar of segments, the step count, a title and one
/// line of help.
class WizardStepHeader extends StatelessWidget {
  const WizardStepHeader({
    super.key,
    required this.step,
    required this.count,
    required this.title,
    required this.help,
  });

  final int step;
  final int count;
  final String title;
  final String help;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Semantics(
      container: true,
      label: 'Step ${step + 1} of $count: $title',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 6,
        children: [
          ExcludeSemantics(
            child: Row(
              spacing: 6,
              children: [
                for (var i = 0; i < count; i++)
                  Expanded(
                    child: AnimatedContainer(
                      duration: Timings.fast,
                      height: 4,
                      decoration: ShapeDecoration(
                        shape: const StadiumBorder(),
                        color: i <= step
                            ? scheme.primary
                            : scheme.outlineVariant,
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          ExcludeSemantics(
            child: Text(
              'STEP ${step + 1} OF $count',
              style: theme.textTheme.labelSmall?.copyWith(
                color: scheme.primary,
                letterSpacing: 1.2,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          Text(
            title,
            style: theme.textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          Text(
            help,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

/// A rule a step could not pass, shown above its fields.
class WizardError extends StatelessWidget {
  const WizardError(this.message, {super.key});
  final String message;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: ShapeDecoration(
        color: scheme.errorContainer,
        shape: squircle(Radii.medium),
      ),
      child: Row(
        spacing: 10,
        children: [
          Icon(
            Icons.error_outline_rounded,
            size: 20,
            color: scheme.onErrorContainer,
          ),
          Expanded(
            child: Text(
              message,
              style: TextStyle(color: scheme.onErrorContainer),
            ),
          ),
        ],
      ),
    );
  }
}

/// Back and Next (or Create) floating over the bottom of the page. Put it
/// in a [Stack] over the content and leave [Sizes.floatingBarClearance]
/// under the content, so the last field can scroll clear of it.
class WizardBottomBar extends StatelessWidget {
  const WizardBottomBar({
    super.key,
    required this.canGoBack,
    required this.last,
    required this.busy,
    required this.onBack,
    required this.onNext,
    this.maxWidth = Sizes.contentMax,
    this.sidePadding = 16,
    this.nextLabel,
    this.nextIcon,
  });

  final bool canGoBack;
  final bool last;
  final bool busy;
  final VoidCallback onBack;
  final VoidCallback onNext;
  final double maxWidth;

  /// Space at each side, to line the buttons up with the content above.
  final double sidePadding;

  /// Replace "Next" / "Create order" (e.g. "Save").
  final String? nextLabel;
  final IconData? nextIcon;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final dark = Theme.of(context).brightness == Brightness.dark;

    /// A soft shadow so a button reads as floating over whatever scrolls
    /// beneath it.
    Widget lifted(Widget button) => DecoratedBox(
      decoration: ShapeDecoration(
        shape: squircle(Radii.medium),
        shadows: [
          BoxShadow(
            color: Colors.black.withValues(alpha: dark ? 0.5 : 0.22),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: button,
    );

    return SafeArea(
      top: false,
      child: ContentWidth(
        maxWidth: maxWidth,
        child: Padding(
          padding: EdgeInsets.fromLTRB(sidePadding, 12, sidePadding, 14),
          child: Row(
            children: [
              if (canGoBack)
                lifted(
                  FilledButton.icon(
                    style: FilledButton.styleFrom(
                      minimumSize: const Size(0, 48),
                      backgroundColor: scheme.surfaceContainerHighest,
                      foregroundColor: scheme.onSurface,
                    ),
                    onPressed: busy ? null : onBack,
                    icon: const Icon(Icons.arrow_back_rounded),
                    label: const Text('Back'),
                  ),
                ),
              const Spacer(),
              lifted(
                FilledButton.icon(
                  style: FilledButton.styleFrom(
                    minimumSize: const Size(150, 48),
                  ),
                  onPressed: busy ? null : onNext,
                  icon: Icon(
                    nextIcon ??
                        (last
                            ? Icons.check_rounded
                            : Icons.arrow_forward_rounded),
                  ),
                  iconAlignment: last || nextIcon != null
                      ? IconAlignment.start
                      : IconAlignment.end,
                  label: Text(nextLabel ?? (last ? 'Create order' : 'Next')),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// A small caption above a group of choices.
class WizardLabel extends StatelessWidget {
  const WizardLabel(this.text, {super.key, this.hint});
  final String text;
  final String? hint;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;
    return Text.rich(
      TextSpan(
        children: [
          TextSpan(text: text, style: theme.textTheme.titleSmall),
          if (hint != null)
            TextSpan(
              text: '  $hint',
              style: theme.textTheme.bodySmall?.copyWith(color: muted),
            ),
        ],
      ),
    );
  }
}
