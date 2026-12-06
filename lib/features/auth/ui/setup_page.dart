import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/ui/ui.dart';
import '../../../core/core.dart';
import 'auth_controller.dart';
import 'auth_layout.dart';

/// First run: create the Owner account.
class SetupPage extends ConsumerStatefulWidget {
  const SetupPage({super.key});

  @override
  ConsumerState<SetupPage> createState() => _SetupPageState();
}

class _SetupPageState extends ConsumerState<SetupPage> with BusyRunner {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _username = TextEditingController();
  final _password = TextEditingController();
  final _confirm = TextEditingController();

  @override
  void dispose() {
    _name.dispose();
    _username.dispose();
    _password.dispose();
    _confirm.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_form.currentState!.validate()) return;
    await runBusy(
      () => ref
          .read(authControllerProvider.notifier)
          .setupOwner(
            displayName: _name.text,
            username: _username.text,
            password: _password.text,
          ),
    );
  }

  @override
  Widget build(BuildContext context) => AuthLayout(
    title: 'Set up your shop',
    subtitle:
        'Create the Owner account. There is no password recovery, so keep '
        'these details safe.',
    child: Form(
      key: _form,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 14,
        children: [
          TextFormField(
            controller: _name,
            decoration: const InputDecoration(labelText: 'Your name'),
            textCapitalization: TextCapitalization.words,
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
          TextFormField(
            controller: _confirm,
            decoration: const InputDecoration(labelText: 'Confirm password'),
            obscureText: true,
            onFieldSubmitted: (_) => _submit(),
            validator: (v) =>
                v != _password.text ? 'Passwords do not match' : null,
          ),
          const SizedBox(height: 4),
          FilledButton(
            onPressed: busy ? null : _submit,
            child: const Text('Create Owner account'),
          ),
        ],
      ),
    ),
  );
}
