import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:optical/core/core.dart';
import 'package:optical/core/database/database.dart';
import 'package:optical/features/auth/auth.dart';
import 'package:optical/features/auth/data/password_hasher.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../support/test_db.dart';

void main() {
  late AppDatabase db;
  late ProviderContainer container;

  Future<void> boot() async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    db = inMemoryDb();
    container = ProviderContainer(
      overrides: [
        databaseProvider.overrideWithValue(db),
        sharedPreferencesProvider.overrideWithValue(prefs),
        passwordHasherProvider.overrideWithValue(
          const PasswordHasher(iterations: 1000),
        ),
      ],
    );
    // Keep the controller alive for the whole test.
    container.listen(authControllerProvider, (_, _) {});
  }

  setUp(boot);
  tearDown(() async {
    container.dispose();
    await db.close();
  });

  AuthController controller() =>
      container.read(authControllerProvider.notifier);
  AuthStatus? status() => container.read(authControllerProvider).value?.status;

  Future<void> setUpOwnerAndStaff() async {
    await container.read(authControllerProvider.future);
    await controller().setupOwner(
      displayName: 'Owner',
      username: 'owner',
      password: 'secret1',
    );
    await container
        .read(userRepositoryProvider)
        .createUser(
          actingRole: UserRole.owner,
          username: 'staff',
          displayName: 'Staff',
          password: 'secret2',
          role: UserRole.staff,
        );
    await controller().logout();
  }

  test('a fresh database needs setup, then setup signs the owner in', () async {
    expect(
      await container.read(authControllerProvider.future),
      isA<AuthState>(),
    );
    expect(status(), AuthStatus.needsSetup);
    await controller().setupOwner(
      displayName: 'Owner',
      username: 'owner',
      password: 'secret1',
    );
    expect(status(), AuthStatus.loggedIn);
    expect(
      () => controller().setupOwner(
        displayName: 'Again',
        username: 'again',
        password: 'secret1',
      ),
      throwsA(isA<DomainException>()),
    );
  });

  test('login checks the password; logout signs out', () async {
    await setUpOwnerAndStaff();
    expect(status(), AuthStatus.loggedOut);
    await expectLater(
      controller().login('staff', 'wrong'),
      throwsA(isA<DomainException>()),
    );
    await controller().login('staff', 'secret2');
    expect(status(), AuthStatus.loggedIn);
    await controller().logout();
    expect(status(), AuthStatus.loggedOut);
  });

  test('a signed-in user who is deactivated is signed out', () async {
    await setUpOwnerAndStaff();
    await controller().login('staff', 'secret2');
    final staffId = container.read(authControllerProvider).value!.user!.id;
    final owner = (await container
        .read(userRepositoryProvider)
        .verifyCredentials('owner', 'secret1'))!;

    await container
        .read(userRepositoryProvider)
        .setActive(
          actingRole: UserRole.owner,
          actingUserId: owner.id,
          userId: staffId,
          active: false,
        );
    await pumpEventQueue();

    expect(status(), AuthStatus.loggedOut);
    expect(container.read(sessionStoreProvider).read(), isNull);
  });

  test('a signed-in user stays signed in when someone else changes', () async {
    await setUpOwnerAndStaff();
    await controller().login('owner', 'secret1');
    final owner = container.read(authControllerProvider).value!.user!;
    final staff = (await container
        .read(userRepositoryProvider)
        .verifyCredentials('staff', 'secret2'))!;
    await container
        .read(userRepositoryProvider)
        .setActive(
          actingRole: UserRole.owner,
          actingUserId: owner.id,
          userId: staff.id,
          active: false,
        );
    await pumpEventQueue();
    expect(status(), AuthStatus.loggedIn);
  });
}
