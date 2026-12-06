import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/core.dart';
import '../../auth/auth.dart';
import 'floating_bar.dart';
import 'nav_destination.dart';
import 'sidebar.dart';

export 'nav_destination.dart' show Branch;

/// A floating tab bar on phones, a docked sidebar on wider screens.
class AppShell extends ConsumerWidget {
  const AppShell({super.key, required this.navigationShell});
  final StatefulNavigationShell navigationShell;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final perms = ref.watch(permissionsProvider);
    final destinations = [
      for (final d in navDestinations)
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
            Sidebar(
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
      bottomNavigationBar: FloatingBar(
        destinations: phone,
        current: shown,
        onSelected: go,
      ),
    );
  }
}
