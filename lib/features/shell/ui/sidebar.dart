import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/core.dart';
import '../../../core/ui/ui.dart';
import '../../auth/auth.dart';
import 'nav_destination.dart';

/// The docked sidebar of wide windows.
class Sidebar extends ConsumerWidget {
  const Sidebar({
    super.key,
    required this.destinations,
    required this.current,
    required this.onSelected,
    required this.extended,
  });

  final List<NavDestination> destinations;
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

    Widget group(String? title, Iterable<NavDestination> items) => Column(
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
          SideItem(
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
              Brand(extended: extended),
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
              UserCard(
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

class Brand extends StatelessWidget {
  const Brand({super.key, required this.extended});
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
        LensMark(width: 40, color: oc.onHero),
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

class SideItem extends StatelessWidget {
  const SideItem({
    super.key,
    required this.destination,
    required this.selected,
    required this.extended,
    required this.onTap,
  });

  final NavDestination destination;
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

class UserCard extends StatelessWidget {
  const UserCard({
    super.key,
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
