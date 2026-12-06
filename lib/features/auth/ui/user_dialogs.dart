import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/core.dart';
import '../../../core/ui/ui.dart';
import '../domain/app_user.dart';
import 'auth_controller.dart';

Future<void> showAddStaff(BuildContext context) =>
    showDialog<void>(context: context, builder: (_) => const AddStaffDialog());

class AddStaffDialog extends ConsumerStatefulWidget {
  const AddStaffDialog({super.key});

  @override
  ConsumerState<AddStaffDialog> createState() => _AddStaffDialogState();
}

class _AddStaffDialogState extends ConsumerState<AddStaffDialog>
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

class ResetPasswordDialog extends ConsumerStatefulWidget {
  const ResetPasswordDialog({super.key, required this.user});
  final AppUser user;

  @override
  ConsumerState<ResetPasswordDialog> createState() =>
      _ResetPasswordDialogState();
}

class _ResetPasswordDialogState extends ConsumerState<ResetPasswordDialog>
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
