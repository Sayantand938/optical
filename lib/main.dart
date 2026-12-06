import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app.dart';
import 'core/core.dart';
import 'dev/dev_seed.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();
  final container = ProviderContainer(
    overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
  );
  await seedDevAccountsIfEmpty(container.read(userRepositoryProvider));
  await seedDevDataIfEmpty(
    users: container.read(userRepositoryProvider),
    customers: container.read(customerRepositoryProvider),
    consultants: container.read(consultantRepositoryProvider),
    orders: container.read(orderRepositoryProvider),
  );
  runApp(
    UncontrolledProviderScope(container: container, child: const OpticalApp()),
  );
}
