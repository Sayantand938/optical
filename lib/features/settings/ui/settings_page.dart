import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/core.dart';
import '../../../core/ui/ui.dart';
import '../../auth/auth.dart';
import 'account_hero.dart';
import 'appearance_choices.dart';
import 'settings_controller.dart';
import 'settings_widgets.dart';
import 'shop_details_section.dart';

class SettingsPage extends ConsumerWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);
    final controller = ref.read(settingsProvider.notifier);
    final user = ref.watch(currentUserProvider);
    final perms = ref.watch(permissionsProvider);
    final wide = isWideLayout(context);

    final hero = AccountHero(
      user: user,
      fill: wide,
      onLogout: () => ref.read(authControllerProvider.notifier).logout(),
    );
    final appearance = SettingsPanel(
      title: 'Appearance',
      expand: wide,
      child: ModeChoices(
        selected: settings.mode,
        fill: wide,
        onChanged: controller.setMode,
      ),
    );
    final links = [
      if (perms.canManageUsers)
        SettingsLinkTile(
          icon: Icons.admin_panel_settings_outlined,
          title: 'Users',
          subtitle: 'Add staff, reset passwords, deactivate',
          onTap: () => context.go('/users'),
        ),
      if (perms.canBackupRestore)
        SettingsLinkTile(
          icon: Icons.cloud_upload_outlined,
          title: 'Backup and restore',
          subtitle: 'Save a copy of all shop data',
          onTap: () => context.go('/backup'),
        ),
    ];
    final children = [
      if (wide)
        // The bento: identity on the left, appearance on the right, both
        // the same height.
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 16,
            children: [
              Expanded(flex: 5, child: hero),
              Expanded(flex: 7, child: appearance),
            ],
          ),
        )
      else
        Column(spacing: 12, children: [hero, appearance]),
      if (links.isNotEmpty)
        SettingsSection(
          title: 'Shop',
          child: wide
              ? IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: 16,
                    children: [for (final l in links) Expanded(child: l)],
                  ),
                )
              : Column(spacing: 12, children: links),
        ),
      SettingsSection(
        title: 'Theme',
        subtitle: 'Applies to this device only.',
        child: SettingsPanel(
          child: LayoutBuilder(
            builder: (context, box) {
              const gap = 10.0;
              final columns = (box.maxWidth / 150).floor().clamp(2, 5);
              final width = (box.maxWidth - gap * (columns - 1)) / columns;
              return Wrap(
                spacing: gap,
                runSpacing: gap,
                children: [
                  for (final p in appPalettes)
                    SizedBox(
                      width: width,
                      child: PaletteCard(
                        palette: p,
                        selected: p.id == paletteById(settings.paletteId).id,
                        onTap: () => controller.setPalette(p.id),
                      ),
                    ),
                ],
              );
            },
          ),
        ),
      ),
      const SettingsSection(
        title: 'Shop details',
        subtitle: 'Name, description and contact. Kept on this device.',
        child: ShopDetailsSection(),
      ),
    ];

    final list = [
      for (var i = 0; i < children.length; i++) ...[
        if (i > 0) SizedBox(height: wide ? 28 : 24),
        FadeSlideIn(index: i, child: children[i]),
      ],
    ];

    if (!wide) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('Settings'),
          actions: const [AccountMenuButton()],
        ),
        body: ContentWidth(
          child: ListView(
            padding: EdgeInsets.fromLTRB(16, 4, 16, listBottomInset(context)),
            children: list,
          ),
        ),
      );
    }
    return Scaffold(
      body: ContentWidth(
        maxWidth: Sizes.desktopMax,
        child: ListView(
          padding: kDesktopPadding,
          children: [
            const PageHeader(
              title: 'Settings',
              subtitle: 'Your account, the look of the app and the shop',
            ),
            const SizedBox(height: 20),
            ...list,
          ],
        ),
      ),
    );
  }
}
