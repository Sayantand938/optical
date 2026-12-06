import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/core.dart';
import '../../../core/ui/ui.dart';
import '../domain/app_user.dart';
import 'account_menu.dart';
import 'auth_controller.dart';
import 'user_dialogs.dart';
import 'user_tiles.dart';

final usersProvider = StreamProvider.autoDispose<List<AppUser>>(
  (ref) => ref.watch(userRepositoryProvider).watchAll(),
);

class UsersPage extends ConsumerWidget {
  const UsersPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final users = ref.watch(usersProvider);
    final me = ref.watch(currentUserProvider);
    final wide = isWideLayout(context);

    Widget content(List<AppUser> list) {
      final active = list.where((u) => u.isActive).length;
      final stats = UserStats(active: active, inactive: list.length - active);
      if (wide) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 16,
          children: [
            FadeSlideIn(child: stats),
            FadeSlideIn(
              index: 1,
              child: DataTableCard(
                cols: userCols,
                headers: const ['User', 'Username', 'Role', 'Status', ''],
                rows: [
                  for (final u in list) UserRow(user: u, isMe: u.id == me.id),
                ],
              ),
            ),
          ],
        );
      }
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 12,
        children: [
          FadeSlideIn(child: stats),
          for (var i = 0; i < list.length; i++)
            FadeSlideIn(
              index: i + 1,
              child: UserCard(user: list[i], isMe: list[i].id == me.id),
            ),
        ],
      );
    }

    final body = users.when(
      loading: () => const Padding(
        padding: EdgeInsets.symmetric(vertical: 48),
        child: Center(child: CircularProgressIndicator()),
      ),
      error: (e, _) => Center(child: Text('$e')),
      data: content,
    );

    if (!wide) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('Users'),
          actions: const [AccountMenuButton()],
        ),
        floatingActionButton: FloatingActionButton.extended(
          onPressed: () => unawaited(showAddStaff(context)),
          icon: const Icon(Icons.person_add_outlined),
          label: const Text('Add staff'),
        ),
        body: ContentWidth(
          child: ListView(
            padding: EdgeInsets.fromLTRB(16, 4, 16, listBottomInset(context)),
            children: [body],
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
            PageHeader(
              title: 'Users',
              subtitle: users.maybeWhen(
                data: (l) => l.length == 1 ? '1 user' : '${l.length} users',
                orElse: () => null,
              ),
              action: FilledButton.icon(
                onPressed: () => unawaited(showAddStaff(context)),
                icon: const Icon(Icons.person_add_outlined),
                label: const Text('Add staff'),
              ),
            ),
            const SizedBox(height: 20),
            body,
          ],
        ),
      ),
    );
  }
}
