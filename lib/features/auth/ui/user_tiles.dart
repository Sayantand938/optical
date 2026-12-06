import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/core.dart';
import '../../../core/ui/ui.dart';
import '../domain/app_user.dart';
import 'auth_controller.dart';
import 'user_dialogs.dart';

/// Columns of the wide table: person, username, role, status, menu.
const userCols = [
  Col.flex(3, min: 220),
  Col.fixed(160),
  Col.fixed(110),
  Col.fixed(110),
  Col.fixed(48),
];

/// How many accounts can log in and how many cannot.
class UserStats extends StatelessWidget {
  const UserStats({super.key, required this.active, required this.inactive});
  final int active;
  final int inactive;

  @override
  Widget build(BuildContext context) => IntrinsicHeight(
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 12,
      children: [
        Expanded(
          child: StatCard(
            label: 'Active',
            value: Text('$active'),
            hint: 'Can log in',
            icon: Icons.verified_user_outlined,
          ),
        ),
        Expanded(
          child: StatCard(
            label: 'Inactive',
            value: Text('$inactive'),
            hint: 'Cannot log in',
            icon: Icons.block_outlined,
            tint: inactive > 0 ? Theme.of(context).colorScheme.outline : null,
          ),
        ),
      ],
    ),
  );
}

/// Reset password, deactivate or reactivate: shared by the card and the row.
class UserMenu extends ConsumerWidget {
  const UserMenu({super.key, required this.user, required this.isMe});
  final AppUser user;
  final bool isMe;

  @override
  Widget build(BuildContext context, WidgetRef ref) => PopupMenuButton<String>(
    tooltip: 'Actions for ${user.displayName}',
    icon: const Icon(Icons.more_vert_rounded),
    onSelected: (action) async {
      final repo = ref.read(userRepositoryProvider);
      await guarded(context, () async {
        switch (action) {
          case 'reset':
            await showDialog<void>(
              context: context,
              builder: (_) => ResetPasswordDialog(user: user),
            );
          case 'toggle':
            await repo.setActive(
              actingRole: ref.read(currentRoleProvider),
              actingUserId: ref.read(currentUserProvider).id,
              userId: user.id,
              active: !user.isActive,
            );
        }
      });
    },
    itemBuilder: (_) => [
      const PopupMenuItem(value: 'reset', child: Text('Reset password')),
      if (!isMe)
        PopupMenuItem(
          value: 'toggle',
          child: Text(user.isActive ? 'Deactivate' : 'Reactivate'),
        ),
    ],
  );
}

/// A small tinted label: the role, or "Inactive".
class UserTag extends StatelessWidget {
  const UserTag(this.text, {super.key, required this.fg, required this.bg});
  final String text;
  final Color fg;
  final Color bg;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
    decoration: ShapeDecoration(color: bg, shape: const StadiumBorder()),
    child: Text(
      text,
      style: Theme.of(context).textTheme.labelMedium?.copyWith(color: fg),
    ),
  );
}

/// Role and, for a deactivated account, "Inactive".
class UserTags extends StatelessWidget {
  const UserTags({super.key, required this.user});
  final AppUser user;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Wrap(
      spacing: 6,
      runSpacing: 6,
      children: [
        UserTag(
          user.role.label,
          fg: scheme.onPrimaryContainer,
          bg: scheme.primaryContainer,
        ),
        if (!user.isActive)
          UserTag(
            'Inactive',
            fg: scheme.onSurfaceVariant,
            bg: scheme.surfaceContainerHighest,
          ),
      ],
    );
  }
}

String userNameOf(AppUser user, bool isMe) =>
    isMe ? '${user.displayName} (you)' : user.displayName;

/// One account on a phone: a tile with avatar, name, tags and the menu.
class UserCard extends StatelessWidget {
  const UserCard({super.key, required this.user, required this.isMe});
  final AppUser user;
  final bool isMe;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final muted = user.isActive ? null : scheme.outline;
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 6, 12),
      decoration: cardDecoration(context),
      child: Row(
        spacing: 14,
        children: [
          InitialAvatar(user.displayName),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 6,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      userNameOf(user, isMe),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleSmall?.copyWith(color: muted),
                    ),
                    Text(
                      '@${user.username}',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
                UserTags(user: user),
              ],
            ),
          ),
          UserMenu(user: user, isMe: isMe),
        ],
      ),
    );
  }
}

/// One account on a wide window: a row of the table.
class UserRow extends StatelessWidget {
  const UserRow({super.key, required this.user, required this.isMe});
  final AppUser user;
  final bool isMe;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final muted = user.isActive ? null : scheme.outline;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      child: GridRow(
        cols: userCols,
        cells: [
          Row(
            spacing: 12,
            children: [
              InitialAvatar(user.displayName),
              Expanded(
                child: Text(
                  userNameOf(user, isMe),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontSize: 15,
                    color: muted,
                  ),
                ),
              ),
            ],
          ),
          Text(
            '@${user.username}',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(color: scheme.onSurfaceVariant),
          ),
          Align(
            alignment: Alignment.centerLeft,
            child: UserTag(
              user.role.label,
              fg: scheme.onPrimaryContainer,
              bg: scheme.primaryContainer,
            ),
          ),
          Text(
            user.isActive ? 'Active' : 'Inactive',
            style: TextStyle(
              color: user.isActive ? scheme.onSurface : scheme.outline,
            ),
          ),
          UserMenu(user: user, isMe: isMe),
        ],
      ),
    );
  }
}
