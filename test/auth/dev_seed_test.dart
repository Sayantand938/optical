import 'package:flutter_test/flutter_test.dart';
import 'package:optical/core/core.dart';
import 'package:optical/core/database/database.dart';
import 'package:optical/dev/dev_seed.dart';
import 'package:optical/features/auth/data/drift_user_repository.dart';
import 'package:optical/features/auth/data/password_hasher.dart';

import '../support/test_db.dart';

void main() {
  late AppDatabase db;
  late DriftUserRepository repo;

  setUp(() {
    db = inMemoryDb();
    repo = DriftUserRepository(db, const PasswordHasher(iterations: 1000));
  });
  tearDown(() => db.close());

  test('seeds a working owner and staff login on an empty database', () async {
    expect(await seedDevAccountsIfEmpty(repo), isTrue);
    final owner = await repo.verifyCredentials(
      DevConfig.ownerUsername,
      DevConfig.ownerPassword,
    );
    final staff = await repo.verifyCredentials(
      DevConfig.staffUsername,
      DevConfig.staffPassword,
    );
    expect(owner?.role, UserRole.owner);
    expect(staff?.role, UserRole.staff);
  });

  test('does nothing once an owner exists', () async {
    await seedDevAccountsIfEmpty(repo);
    expect(await seedDevAccountsIfEmpty(repo), isFalse);
    expect(await repo.watchAll().first, hasLength(2));
  });
}
