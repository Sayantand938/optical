import 'package:flutter_test/flutter_test.dart';
import 'package:optical/core/core.dart';
import 'package:optical/core/database/database.dart';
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

  Future<String> owner() async => (await repo.createUser(
    actingRole: UserRole.owner,
    username: 'Boss',
    displayName: 'The Boss',
    password: 'secret1',
    role: UserRole.owner,
  )).id;

  test('hasOwner flips after the owner is created', () async {
    expect(await repo.hasOwner(), isFalse);
    await owner();
    expect(await repo.hasOwner(), isTrue);
  });

  test('login is case-insensitive on username, strict on password', () async {
    await owner();
    expect(
      (await repo.verifyCredentials(' BOSS ', 'secret1'))?.displayName,
      'The Boss',
    );
    expect(await repo.verifyCredentials('boss', 'wrong'), isNull);
    expect(await repo.verifyCredentials('nobody', 'secret1'), isNull);
  });

  test('staff cannot manage users', () async {
    final ownerId = await owner();
    final staff = await repo.createUser(
      actingRole: UserRole.owner,
      username: 'asha',
      displayName: 'Asha',
      password: 'secret1',
      role: UserRole.staff,
    );
    await expectLater(
      repo.createUser(
        actingRole: UserRole.staff,
        username: 'x',
        displayName: 'X',
        password: 'secret1',
        role: UserRole.staff,
      ),
      throwsA(isA<DomainException>()),
    );
    await expectLater(
      repo.resetPassword(staff.id, 'newsecret', actingRole: UserRole.staff),
      throwsA(isA<DomainException>()),
    );
    await expectLater(
      repo.setActive(
        actingRole: UserRole.staff,
        actingUserId: staff.id,
        userId: ownerId,
        active: false,
      ),
      throwsA(isA<DomainException>()),
    );
  });

  test('usernames are unique', () async {
    await owner();
    expect(
      () => repo.createUser(
        actingRole: UserRole.owner,
        username: 'boss',
        displayName: 'X',
        password: 'secret1',
        role: UserRole.staff,
      ),
      throwsA(isA<DomainException>()),
    );
  });

  test('deactivated staff cannot log in but stay readable by id', () async {
    final ownerId = await owner();
    final staff = await repo.createUser(
      actingRole: UserRole.owner,
      username: 'asha',
      displayName: 'Asha',
      password: 'secret1',
      role: UserRole.staff,
    );
    await repo.setActive(
      actingRole: UserRole.owner,
      actingUserId: ownerId,
      userId: staff.id,
      active: false,
    );
    expect(await repo.verifyCredentials('asha', 'secret1'), isNull);
    expect((await repo.getById(staff.id))?.displayName, 'Asha');

    await repo.setActive(
      actingRole: UserRole.owner,
      actingUserId: ownerId,
      userId: staff.id,
      active: true,
    );
    expect(await repo.verifyCredentials('asha', 'secret1'), isNotNull);
  });

  test('owner cannot deactivate themselves', () async {
    final ownerId = await owner();
    expect(
      () => repo.setActive(
        actingRole: UserRole.owner,
        actingUserId: ownerId,
        userId: ownerId,
        active: false,
      ),
      throwsA(isA<DomainException>()),
    );
  });

  test('the last active owner cannot be deactivated by anyone', () async {
    final ownerId = await owner();
    final staff = await repo.createUser(
      actingRole: UserRole.owner,
      username: 'asha',
      displayName: 'Asha',
      password: 'secret1',
      role: UserRole.staff,
    );
    expect(
      () => repo.setActive(
        actingRole: UserRole.owner,
        actingUserId: staff.id,
        userId: ownerId,
        active: false,
      ),
      throwsA(isA<DomainException>()),
    );
  });

  test('reset password replaces the old one', () async {
    final ownerId = await owner();
    await repo.resetPassword(ownerId, 'newsecret', actingRole: UserRole.owner);
    expect(await repo.verifyCredentials('boss', 'secret1'), isNull);
    expect(await repo.verifyCredentials('boss', 'newsecret'), isNotNull);
  });
}
