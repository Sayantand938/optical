import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/core.dart';
import 'auth_controller.dart';

/// App bar action showing who is logged in, with a logout entry.
class AccountMenuButton extends ConsumerWidget {
  const AccountMenuButton({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // The sidebar already shows who is logged in on wide screens.
    if (MediaQuery.sizeOf(context).width >= Breakpoints.phone) {
      return const SizedBox.shrink();
    }
    final user = ref.watch(currentUserProvider);
    return PopupMenuButton<String>(
      tooltip: 'Account',
      icon: const Icon(Icons.account_circle_outlined),
      onSelected: (_) => ref.read(authControllerProvider.notifier).logout(),
      itemBuilder: (_) => [
        PopupMenuItem(
          enabled: false,
          child: Text('${user.displayName} (${user.role.label})'),
        ),
        const PopupMenuDivider(),
        const PopupMenuItem(value: 'logout', child: Text('Log out')),
      ],
    );
  }
}
