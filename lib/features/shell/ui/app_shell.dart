import 'dart:ui' show ImageFilter;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/core.dart';
import '../../../core/ui/ui.dart';
import '../../auth/auth.dart';

class _Destination {
  const _Destination(
    this.branch,
    this.label,
    this.icon,
    this.selectedIcon, {
    this.onPhone = true,
  });
  final int branch; // index of the router branch
  final String label;
  final IconData icon;
  final IconData selectedIcon;

  /// Whether it gets its own tab in the phone bar. Users and Backup do not:
  /// on a phone they are reached from Settings.
  final bool onPhone;
}

/// Branch indexes, in the order the router declares them.
abstract final class Branch {
  static const orders = 0;
  static const customers = 1;
  static const consultants = 2;
  static const users = 3;
  static const backup = 4;
  static const settings = 5;
}

const _all = [
  _Destination(
    Branch.orders,
    'Orders',
    Icons.receipt_long_outlined,
    Icons.receipt_long_rounded,
  ),
  _Destination(
    Branch.customers,
    'Customers',
    Icons.people_outline_rounded,
    Icons.people_rounded,
  ),
  _Destination(
    Branch.consultants,
    'Consultants',
    Icons.medical_services_outlined,
    Icons.medical_services_rounded,
  ),
  _Destination(
    Branch.users,
    'Users',
    Icons.admin_panel_settings_outlined,
    Icons.admin_panel_settings_rounded,
    onPhone: false,
  ),
  _Destination(
    Branch.backup,
    'Backup',
    Icons.cloud_upload_outlined,
    Icons.cloud_upload_rounded,
    onPhone: false,
  ),
  _Destination(
    Branch.settings,
    'Settings',
    Icons.tune_rounded,
    Icons.tune_rounded,
  ),
];

/// A floating tab bar on phones, a docked sidebar on wider screens.
class AppShell extends ConsumerWidget {
  const AppShell({super.key, required this.navigationShell});
  final StatefulNavigationShell navigationShell;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final perms = ref.watch(permissionsProvider);
    final destinations = [
      for (final d in _all)
        if (switch (d.branch) {
          Branch.users => perms.canManageUsers,
          Branch.backup => perms.canBackupRestore,
          _ => true,
        })
          d,
    ];
    final current = navigationShell.currentIndex;

    void go(int branch) => navigationShell.goBranch(
      branch,
      initialLocation: branch == navigationShell.currentIndex,
    );

    final width = MediaQuery.sizeOf(context).width;
    if (width >= Breakpoints.phone) {
      return Scaffold(
        body: Row(
          children: [
            _Sidebar(
              destinations: destinations,
              current: current,
              onSelected: go,
              extended: width >= Breakpoints.sidebarExtended,
            ),
            Expanded(child: navigationShell),
          ],
        ),
      );
    }

    final phone = [
      for (final d in destinations)
        if (d.onPhone) d,
    ];
    // Users and Backup live under Settings on a phone.
    final shown = (current == Branch.users || current == Branch.backup)
        ? Branch.settings
        : current;
    return Scaffold(
      extendBody: true,
      body: navigationShell,
      bottomNavigationBar: _FloatingBar(
        destinations: phone,
        current: shown,
        onSelected: go,
      ),
    );
  }
}

// ---- phone: floating tab bar ---------------------------------------------

class _FloatingBar extends StatelessWidget {
  const _FloatingBar({
    required this.destinations,
    required this.current,
    required this.onSelected,
  });

  final List<_Destination> destinations;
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
                    _BarItem(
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

class _BarItem extends StatelessWidget {
  const _BarItem({
    required this.destination,
    required this.selected,
    required this.onTap,
  });

  final _Destination destination;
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

// ---- wide: floating sidebar ----------------------------------------------

class _Sidebar extends ConsumerWidget {
  const _Sidebar({
    required this.destinations,
    required this.current,
    required this.onSelected,
    required this.extended,
  });

  final List<_Destination> destinations;
  final int current;
  final void Function(int branch) onSelected;
  final bool extended;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final oc = context.oc;
    final user = ref.watch(currentUserProvider);
    final main = destinations.where((d) => d.branch <= Branch.consultants);
    final admin = destinations.where(
      (d) => d.branch == Branch.users || d.branch == Branch.backup,
    );
    final settings = destinations.where((d) => d.branch == Branch.settings);

    Widget group(String? title, Iterable<_Destination> items) => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 4,
      children: [
        if (title != null && extended)
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 16, 14, 6),
            child: Text(
              title.toUpperCase(),
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                color: oc.onHero.withValues(alpha: 0.5),
                letterSpacing: 1.2,
                fontWeight: FontWeight.w700,
              ),
            ),
          )
        else if (title != null)
          const SizedBox(height: 10),
        for (final d in items)
          _SideItem(
            destination: d,
            selected: d.branch == current,
            extended: extended,
            onTap: () => onSelected(d.branch),
          ),
      ],
    );

    return Padding(
      padding: const EdgeInsets.fromLTRB(
        Sizes.sidebarInset,
        Sizes.sidebarInset,
        0,
        Sizes.sidebarInset,
      ),
      child: SizedBox(
        width: extended ? Sizes.sidebarExtended : Sizes.sidebarCompact,
        child: HeroPanel(
          radius: Radii.xl,
          ringsAt: Alignment.bottomLeft,
          padding: EdgeInsets.fromLTRB(
            extended ? 14 : 10,
            22,
            extended ? 14 : 10,
            12,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _Brand(extended: extended),
              const SizedBox(height: 14),
              Expanded(
                child: ListView(
                  padding: EdgeInsets.zero,
                  children: [
                    group(null, main),
                    if (admin.isNotEmpty) group('Admin', admin),
                    group('You', settings),
                  ],
                ),
              ),
              _UserCard(
                name: user.displayName,
                role: user.role.label,
                extended: extended,
                onLogout: () =>
                    ref.read(authControllerProvider.notifier).logout(),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Brand extends StatelessWidget {
  const _Brand({required this.extended});
  final bool extended;

  @override
  Widget build(BuildContext context) {
    final oc = context.oc;
    return Row(
      mainAxisAlignment: extended
          ? MainAxisAlignment.start
          : MainAxisAlignment.center,
      spacing: 10,
      children: [
        if (extended) const SizedBox(width: 4),
        LensMark(width: 40, color: oc.onHero, glint: oc.glint),
        if (extended)
          Text(
            'Optical',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
              color: oc.onHero,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.6,
            ),
          ),
      ],
    );
  }
}

class _SideItem extends StatelessWidget {
  const _SideItem({
    required this.destination,
    required this.selected,
    required this.extended,
    required this.onTap,
  });

  final _Destination destination;
  final bool selected;
  final bool extended;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final oc = context.oc;
    final fg = selected ? oc.onHero : oc.onHero.withValues(alpha: 0.68);
    final item = Material(
      type: MaterialType.transparency,
      child: InkWell(
        onTap: onTap,
        customBorder: squircle(Radii.medium),
        hoverColor: Colors.white.withValues(alpha: 0.07),
        splashColor: Colors.white.withValues(alpha: 0.1),
        child: AnimatedContainer(
          duration: Timings.base,
          curve: Curves.easeOutCubic,
          height: 48,
          padding: EdgeInsets.symmetric(horizontal: extended ? 14 : 0),
          decoration: ShapeDecoration(
            color: selected
                ? Colors.white.withValues(alpha: 0.14)
                : Colors.transparent,
            shape: squircle(Radii.medium),
          ),
          child: Row(
            mainAxisAlignment: extended
                ? MainAxisAlignment.start
                : MainAxisAlignment.center,
            spacing: 12,
            children: [
              Icon(
                selected ? destination.selectedIcon : destination.icon,
                size: 22,
                color: selected ? oc.glint : fg,
              ),
              if (extended)
                Expanded(
                  child: Text(
                    destination.label,
                    style: Theme.of(context).textTheme.labelLarge?.copyWith(
                      color: fg,
                      fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                    ),
                  ),
                ),
              if (extended)
                AnimatedContainer(
                  duration: Timings.base,
                  width: selected ? 6 : 0,
                  height: 6,
                  decoration: BoxDecoration(
                    color: oc.glint,
                    shape: BoxShape.circle,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
    return Semantics(
      button: true,
      selected: selected,
      label: destination.label,
      child: extended ? item : Tooltip(message: destination.label, child: item),
    );
  }
}

class _UserCard extends StatelessWidget {
  const _UserCard({
    required this.name,
    required this.role,
    required this.extended,
    required this.onLogout,
  });

  final String name;
  final String role;
  final bool extended;
  final VoidCallback onLogout;

  @override
  Widget build(BuildContext context) {
    final oc = context.oc;
    final theme = Theme.of(context);
    final avatar = InitialAvatar(name, radius: 18);
    if (!extended) {
      return Center(
        child: Tooltip(
          message: 'Log out ($name)',
          child: GestureDetector(onTap: onLogout, child: avatar),
        ),
      );
    }
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: ShapeDecoration(
        color: Colors.white.withValues(alpha: 0.09),
        shape: squircle(Radii.medium),
      ),
      child: Row(
        spacing: 10,
        children: [
          avatar,
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: oc.onHero,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  role,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: oc.onHero.withValues(alpha: 0.6),
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            tooltip: 'Log out',
            onPressed: onLogout,
            icon: Icon(Icons.logout_rounded, color: oc.onHero, size: 20),
          ),
        ],
      ),
    );
  }
}
