import 'package:flutter/foundation.dart';

import '../core/core.dart';
import '../features/auth/auth.dart';

/// Development convenience: known logins so the app can be tried on screen
/// without going through first-run setup.
///
/// Only runs in debug builds (`kDebugMode`), and can be switched off with
/// `--dart-define=SEED_DEV=false`. Remove before real use.
const seedDevAccounts = bool.fromEnvironment('SEED_DEV', defaultValue: true);

/// Creates the dev Owner and Staff accounts if the database has no Owner yet.
/// Returns true if it seeded anything. A no-op outside debug builds.
Future<bool> seedDevAccountsIfEmpty(UserRepository users) async {
  if (!kDebugMode || !seedDevAccounts) return false;
  if (await users.hasOwner()) return false;
  await users.createUser(
    actingRole: UserRole.owner,
    username: DevConfig.ownerUsername,
    displayName: 'Dev Owner',
    password: DevConfig.ownerPassword,
    role: UserRole.owner,
  );
  await users.createUser(
    actingRole: UserRole.owner,
    username: DevConfig.staffUsername,
    displayName: 'Dev Staff',
    password: DevConfig.staffPassword,
    role: UserRole.staff,
  );
  return true;
}
