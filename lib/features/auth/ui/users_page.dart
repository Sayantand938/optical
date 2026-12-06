import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/core.dart';
import '../../../core/ui/ui.dart';
import '../domain/app_user.dart';
import 'account_menu.dart';
import 'auth_controller.dart';

final usersProvider = StreamProvider.autoDispose<List<AppUser>>(
  (ref) => ref.watch(userRepositoryProvider).watchAll(),
);

class UsersPage extends ConsumerWidget {
  const UsersPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final users = ref.watch(usersProvider);
    final me = ref.watch(currentUserProvider);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Users'),
        actions: const [AccountMenuButton()],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => showDialog<void>(
          context: context,
          builder: (_) => const _AddStaffDialog(),
        ),
        icon: const Icon(Icons.person_add_outlined),
        label: const Text('Add staff'),
      ),
      body: users.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('$e')),
        data: (list) => ContentWidth(
          child: ListView.builder(
            padding: EdgeInsets.only(bottom: listBottomInset(context)),
            itemCount: list.length,
            itemBuilder: (context, i) =>
                _UserTile(user: list[i], isMe: list[i].id == me.id),
          ),
        ),
      ),
    );
  }
}

class _UserTile extends ConsumerWidget {
  const _UserTile({required this.user, required this.isMe});
  final AppUser user;
  final bool isMe;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scheme = Theme.of(context).colorScheme;
    final muted = user.isActive ? null : scheme.outline;
    return ListCard(
      child: ListTile(
        leading: InitialAvatar(user.displayName),
        title: Text(
          isMe ? '${user.displayName} (you)' : user.displayName,
          style: TextStyle(color: muted),
        ),
        subtitle: Text(
          '@${user.username} · ${user.role.label}${user.isActive ? '' : ' · Inactive'}',
        ),
        trailing: PopupMenuButton<String>(
          onSelected: (action) async {
            final repo = ref.read(userRepositoryProvider);
            await guarded(context, () async {
              switch (action) {
                case 'reset':
                  await showDialog<void>(
                    context: context,
                    builder: (_) => _ResetPasswordDialog(user: user),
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
        ),
      ),
    );
  }
}

class _AddStaffDialog extends ConsumerStatefulWidget {
  const _AddStaffDialog();

  @override
  ConsumerState<_AddStaffDialog> createState() => _AddStaffDialogState();
}

class _AddStaffDialogState extends ConsumerState<_AddStaffDialog>
    with BusyRunner {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _username = TextEditingController();
  final _password = TextEditingController();

  @override
  void dispose() {
    _name.dispose();
    _username.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    final ok = await runBusy(
      () => ref
          .read(userRepositoryProvider)
          .createUser(
            actingRole: ref.read(currentRoleProvider),
            username: _username.text,
            displayName: _name.text,
            password: _password.text,
            role: UserRole.staff,
          ),
    );
    if (ok && mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: const Text('Add staff account'),
    content: Form(
      key: _form,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        spacing: 12,
        children: [
          TextFormField(
            controller: _name,
            decoration: const InputDecoration(labelText: 'Name'),
            textCapitalization: TextCapitalization.words,
            autofocus: true,
            validator: (v) => requiredText(v, 'Name'),
          ),
          TextFormField(
            controller: _username,
            decoration: const InputDecoration(labelText: 'Username'),
            validator: (v) => requiredText(v, 'Username'),
          ),
          TextFormField(
            controller: _password,
            decoration: const InputDecoration(labelText: 'Password'),
            obscureText: true,
            validator: passwordValidator,
          ),
        ],
      ),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: const Text('Cancel'),
      ),
      FilledButton(onPressed: busy ? null : _save, child: const Text('Create')),
    ],
  );
}

class _ResetPasswordDialog extends ConsumerStatefulWidget {
  const _ResetPasswordDialog({required this.user});
  final AppUser user;

  @override
  ConsumerState<_ResetPasswordDialog> createState() =>
      _ResetPasswordDialogState();
}

class _ResetPasswordDialogState extends ConsumerState<_ResetPasswordDialog>
    with BusyRunner {
  final _form = GlobalKey<FormState>();
  final _password = TextEditingController();

  @override
  void dispose() {
    _password.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    final ok = await runBusy(
      () => ref
          .read(userRepositoryProvider)
          .resetPassword(
            widget.user.id,
            _password.text,
            actingRole: ref.read(currentRoleProvider),
          ),
    );
    if (ok && mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: Text('Reset password for ${widget.user.displayName}'),
    content: Form(
      key: _form,
      child: TextFormField(
        controller: _password,
        decoration: const InputDecoration(labelText: 'New password'),
        obscureText: true,
        autofocus: true,
        validator: passwordValidator,
      ),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: const Text('Cancel'),
      ),
      FilledButton(onPressed: busy ? null : _save, child: const Text('Reset')),
    ],
  );
}
