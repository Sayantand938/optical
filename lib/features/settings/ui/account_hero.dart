import 'package:material_ui/material_ui.dart';

import '../../../core/core.dart';
import '../../../core/ui/ui.dart';
import '../../auth/auth.dart';

/// Who is logged in, on the hero gradient, with the log out button.
class AccountHero extends StatelessWidget {
  const AccountHero({
    super.key,
    required this.user,
    required this.onLogout,
    required this.fill,
  });
  final AppUser user;
  final VoidCallback onLogout;

  /// The tile is stretched to a given height (wide layouts only): the button
  /// drops to the bottom.
  final bool fill;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final oc = context.oc;
    Widget pill(String text) => Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: ShapeDecoration(
        color: oc.onHero.withValues(alpha: 0.16),
        shape: const StadiumBorder(),
      ),
      child: Text(
        text,
        style: theme.textTheme.labelMedium?.copyWith(color: oc.onHero),
      ),
    );
    return HeroPanel(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: fill ? MainAxisSize.max : MainAxisSize.min,
        spacing: 18,
        children: [
          Row(
            spacing: 16,
            children: [
              InitialAvatar(user.displayName, radius: 30),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 8,
                  children: [
                    Text(
                      user.displayName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.headlineSmall?.copyWith(
                        color: oc.onHero,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: [
                        pill(user.role.label),
                        pill('@${user.username}'),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (fill) const Spacer(),
          OutlinedButton.icon(
            onPressed: onLogout,
            icon: const Icon(Icons.logout_rounded),
            label: const Text('Log out'),
            style: OutlinedButton.styleFrom(
              foregroundColor: oc.onHero,
              side: BorderSide(color: oc.onHero.withValues(alpha: 0.4)),
            ),
          ),
        ],
      ),
    );
  }
}
