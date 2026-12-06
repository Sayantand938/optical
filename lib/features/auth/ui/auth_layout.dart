import 'package:material_ui/material_ui.dart';

import '../../../core/core.dart';
import '../../../core/ui/ui.dart';

/// Shared frame for the sign-in and first-run screens: a brand panel and the
/// form, side by side on wide windows and stacked on phones.
class AuthLayout extends StatelessWidget {
  const AuthLayout({
    super.key,
    required this.title,
    required this.subtitle,
    required this.child,
  });

  final String title;
  final String subtitle;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final form = FadeSlideIn(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(title, style: theme.textTheme.headlineMedium),
          const SizedBox(height: 6),
          Text(
            subtitle,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 24),
          child,
        ],
      ),
    );

    return Scaffold(
      body: LayoutBuilder(
        builder: (context, box) {
          if (box.maxWidth >= Breakpoints.authSplit) {
            return Row(
              children: [
                const Expanded(
                  flex: 6,
                  child: Padding(
                    padding: EdgeInsets.all(14),
                    child: SizedBox.expand(child: _BrandPanel(large: true)),
                  ),
                ),
                Expanded(
                  flex: 5,
                  child: Center(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.all(32),
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 400),
                        child: form,
                      ),
                    ),
                  ),
                ),
              ],
            );
          }
          return SingleChildScrollView(
            child: Column(
              children: [
                const SizedBox(height: 240, child: _BrandPanel(large: false)),
                Padding(
                  padding: const EdgeInsets.all(24),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 420),
                    child: form,
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _BrandPanel extends StatelessWidget {
  const _BrandPanel({required this.large});
  final bool large;

  @override
  Widget build(BuildContext context) {
    final oc = context.oc;
    final theme = Theme.of(context);
    final safeTop = MediaQuery.paddingOf(context).top;
    return HeroPanel(
      radius: large ? 36 : 0,
      ringsAt: large ? Alignment.bottomRight : Alignment.topRight,
      padding: EdgeInsets.fromLTRB(
        large ? 40 : 24,
        large ? 40 : safeTop + 20,
        24,
        24,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: large
            ? MainAxisAlignment.spaceBetween
            : MainAxisAlignment.end,
        children: [
          if (large)
            Row(
              spacing: 12,
              children: [
                LensMark(width: 44, color: oc.onHero, glint: oc.glint),
                Text(
                  'Optical',
                  style: theme.textTheme.titleLarge?.copyWith(
                    color: oc.onHero,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 12,
            children: [
              if (!large)
                LensMark(width: 84, color: oc.onHero, glint: oc.glint),
              Text(
                large ? 'Every order,\nfirst fitting\nto final.' : 'Optical',
                style:
                    (large
                            ? theme.textTheme.displaySmall
                            : theme.textTheme.headlineLarge)
                        ?.copyWith(
                          color: oc.onHero,
                          fontWeight: FontWeight.w800,
                          letterSpacing: -1.5,
                          height: 1.05,
                        ),
              ),
              Text(
                'Orders, payments and customers for your eyewear shop.',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: oc.onHero.withValues(alpha: 0.7),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
