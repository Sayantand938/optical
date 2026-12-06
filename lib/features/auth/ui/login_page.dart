import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/foundation.dart' show kDebugMode;
import 'package:material_ui/material_ui.dart';

import '../../../core/ui/ui.dart';
import '../../../core/core.dart';
import '../../../dev/dev_seed.dart';
import 'auth_controller.dart';
import 'auth_layout.dart';

class LoginPage extends ConsumerStatefulWidget {
  const LoginPage({super.key});

  @override
  ConsumerState<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends ConsumerState<LoginPage> with BusyRunner {
  final _form = GlobalKey<FormState>();
  final _username = TextEditingController();
  final _password = TextEditingController();

  @override
  void dispose() {
    _username.dispose();
    _password.dispose();
    super.dispose();
  }

  void _fill(String username, String password) {
    _username.text = username;
    _password.text = password;
  }

  Future<void> _submit() async {
    if (!_form.currentState!.validate()) return;
    await runBusy(
      () => ref
          .read(authControllerProvider.notifier)
          .login(_username.text, _password.text),
    );
  }

  @override
  Widget build(BuildContext context) => AuthLayout(
    title: 'Welcome back',
    subtitle: 'Log in to manage your shop',
    child: Form(
      key: _form,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 14,
        children: [
          TextFormField(
            controller: _username,
            decoration: const InputDecoration(
              labelText: 'Username',
              prefixIcon: Icon(Icons.person_outline_rounded),
            ),
            autofocus: true,
            textInputAction: TextInputAction.next,
            validator: (v) => requiredText(v, 'Username'),
          ),
          TextFormField(
            controller: _password,
            decoration: const InputDecoration(
              labelText: 'Password',
              prefixIcon: Icon(Icons.lock_outline_rounded),
            ),
            obscureText: true,
            onFieldSubmitted: (_) => _submit(),
            validator: (v) => requiredText(v, 'Password'),
          ),
          if (kDebugMode && seedDevAccounts)
            Wrap(
              spacing: 8,
              children: [
                ActionChip(
                  label: const Text('Dev owner'),
                  onPressed: () =>
                      _fill(DevConfig.ownerUsername, DevConfig.ownerPassword),
                ),
                ActionChip(
                  label: const Text('Dev staff'),
                  onPressed: () =>
                      _fill(DevConfig.staffUsername, DevConfig.staffPassword),
                ),
              ],
            ),
          const SizedBox(height: 4),
          FilledButton(
            onPressed: busy ? null : _submit,
            child: busy
                ? const SizedBox.square(
                    dimension: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Text('Log in'),
          ),
        ],
      ),
    ),
  );
}
