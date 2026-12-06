import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/core.dart';
import '../../../core/ui/ui.dart';
import '../../auth/auth.dart';
import '../domain/app_settings.dart';
import 'settings_controller.dart';

class SettingsPage extends ConsumerWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);
    final controller = ref.read(settingsProvider.notifier);
    final user = ref.watch(currentUserProvider);
    final perms = ref.watch(permissionsProvider);
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings'),
        actions: const [AccountMenuButton()],
      ),
      body: ContentWidth(
        child: ListView(
          padding: EdgeInsets.fromLTRB(16, 4, 16, listBottomInset(context)),
          children: [
            FadeSlideIn(
              child: _Section(
                title: 'Appearance',
                child: SizedBox(
                  width: double.infinity,
                  child: SegmentedButton<AppearanceMode>(
                    showSelectedIcon: false,
                    segments: const [
                      ButtonSegment(
                        value: AppearanceMode.system,
                        icon: Icon(Icons.brightness_auto_outlined),
                        label: Text('System'),
                      ),
                      ButtonSegment(
                        value: AppearanceMode.light,
                        icon: Icon(Icons.light_mode_outlined),
                        label: Text('Light'),
                      ),
                      ButtonSegment(
                        value: AppearanceMode.dark,
                        icon: Icon(Icons.dark_mode_outlined),
                        label: Text('Dark'),
                      ),
                    ],
                    selected: {settings.mode},
                    onSelectionChanged: (s) => controller.setMode(s.first),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 24),
            FadeSlideIn(
              index: 1,
              child: _Section(
                title: 'Theme',
                subtitle: 'Applies to this device only.',
                child: LayoutBuilder(
                  builder: (context, box) {
                    const gap = 12.0;
                    final columns = box.maxWidth >= 640 ? 3 : 2;
                    final width =
                        (box.maxWidth - gap * (columns - 1)) / columns;
                    return Wrap(
                      spacing: gap,
                      runSpacing: gap,
                      children: [
                        for (final p in appPalettes)
                          SizedBox(
                            width: width,
                            child: _PaletteCard(
                              palette: p,
                              selected:
                                  p.id == paletteById(settings.paletteId).id,
                              onTap: () => controller.setPalette(p.id),
                            ),
                          ),
                      ],
                    );
                  },
                ),
              ),
            ),
            if (perms.canManageUsers || perms.canBackupRestore) ...[
              const SizedBox(height: 24),
              FadeSlideIn(
                index: 2,
                child: _Section(
                  title: 'Shop',
                  child: Column(
                    spacing: 10,
                    children: [
                      if (perms.canManageUsers)
                        _LinkTile(
                          icon: Icons.admin_panel_settings_outlined,
                          title: 'Users',
                          subtitle: 'Add staff, reset passwords, deactivate',
                          onTap: () => context.go('/users'),
                        ),
                      if (perms.canBackupRestore)
                        _LinkTile(
                          icon: Icons.cloud_upload_outlined,
                          title: 'Backup and restore',
                          subtitle: 'Save a copy of all shop data',
                          onTap: () => context.go('/backup'),
                        ),
                    ],
                  ),
                ),
              ),
            ],
            const SizedBox(height: 24),
            FadeSlideIn(
              index: 3,
              child: _Section(
                title: 'Account',
                child: DecoratedBox(
                  decoration: cardDecoration(context),
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Row(
                      spacing: 14,
                      children: [
                        InitialAvatar(user.displayName, radius: 24),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                user.displayName,
                                style: theme.textTheme.titleMedium,
                              ),
                              Text(
                                '${user.role.label} · @${user.username}',
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: theme.colorScheme.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                        ),
                        OutlinedButton.icon(
                          onPressed: () => ref
                              .read(authControllerProvider.notifier)
                              .logout(),
                          icon: const Icon(Icons.logout_rounded),
                          label: const Text('Log out'),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({required this.title, required this.child, this.subtitle});
  final String title;
  final String? subtitle;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(4, 0, 4, 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: theme.textTheme.titleMedium),
              if (subtitle != null)
                Text(
                  subtitle!,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
            ],
          ),
        ),
        child,
      ],
    );
  }
}

/// One theme: a miniature of the app in that palette, with its name below.
class _PaletteCard extends StatelessWidget {
  const _PaletteCard({
    required this.palette,
    required this.selected,
    required this.onTap,
  });

  final AppPalette palette;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final tones = palette.tones(theme.brightness);
    return Pressable(
      radius: Radii.large,
      semanticLabel: '${palette.name} theme${selected ? ', selected' : ''}',
      onTap: onTap,
      child: AnimatedContainer(
        duration: Timings.base,
        curve: Curves.easeOut,
        padding: const EdgeInsets.all(8),
        decoration: ShapeDecoration(
          color: scheme.surfaceContainerLowest,
          shape: squircle(
            Radii.large,
            side: BorderSide(
              color: selected ? scheme.primary : scheme.outlineVariant,
              width: selected ? 2 : 1,
            ),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AspectRatio(
              aspectRatio: 1.55,
              child: _Miniature(tones: tones, selected: selected),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(6, 10, 6, 6),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(palette.name, style: theme.textTheme.titleSmall),
                  Text(
                    palette.tagline,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Miniature extends StatelessWidget {
  const _Miniature({required this.tones, required this.selected});
  final PaletteTones tones;
  final bool selected;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: ShapeDecoration(
      color: tones.paper,
      shape: squircle(Radii.medium),
    ),
    child: ClipPath(
      clipper: ShapeBorderClipper(shape: squircle(Radii.medium)),
      child: Stack(
        children: [
          // A tiny hero panel, a list row and a button.
          Positioned(
            left: 10,
            right: 10,
            top: 10,
            height: 46,
            child: DecoratedBox(
              decoration: ShapeDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [tones.heroA, tones.heroB],
                ),
                shape: squircle(12),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 10),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    LensMark(
                      width: 30,
                      color: Colors.white,
                      glint: tones.glint,
                    ),
                    Container(
                      width: 24,
                      height: 6,
                      decoration: BoxDecoration(
                        color: tones.glint,
                        borderRadius: BorderRadius.circular(3),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          Positioned(
            left: 10,
            right: 10,
            top: 64,
            height: 18,
            child: DecoratedBox(
              decoration: ShapeDecoration(
                color: tones.card,
                shape: squircle(7, side: BorderSide(color: tones.outline)),
              ),
            ),
          ),
          Positioned(
            left: 10,
            bottom: 10,
            child: Container(
              width: 44,
              height: 16,
              decoration: ShapeDecoration(
                color: tones.primary,
                shape: squircle(6),
              ),
            ),
          ),
          Positioned(
            right: 8,
            bottom: 8,
            child: AnimatedScale(
              scale: selected ? 1 : 0,
              duration: Timings.base,
              curve: Curves.easeOutBack,
              child: Container(
                width: 22,
                height: 22,
                decoration: BoxDecoration(
                  color: tones.primary,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.check_rounded,
                  size: 15,
                  color: tones.onPrimary,
                ),
              ),
            ),
          ),
        ],
      ),
    ),
  );
}

class _LinkTile extends StatelessWidget {
  const _LinkTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Pressable(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: cardDecoration(context),
        child: Row(
          spacing: 14,
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: ShapeDecoration(
                color: scheme.primaryContainer,
                shape: squircle(Radii.medium),
              ),
              child: Icon(icon, color: scheme.onPrimaryContainer),
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: theme.textTheme.titleSmall),
                  Text(
                    subtitle,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            Icon(Icons.chevron_right_rounded, color: scheme.onSurfaceVariant),
          ],
        ),
      ),
    );
  }
}
