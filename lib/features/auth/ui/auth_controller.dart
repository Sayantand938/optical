import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/core.dart';
import '../domain/app_user.dart';
import '../domain/auth_state.dart';
import '../domain/permissions.dart';

final authControllerProvider = AsyncNotifierProvider<AuthController, AuthState>(
  AuthController.new,
);

/// The logged-in user. Only valid below the router's login guard.
final currentUserProvider = Provider<AppUser>((ref) {
  final user = ref.watch(authControllerProvider).value?.user;
  if (user == null) throw StateError('No logged-in user');
  return user;
});

/// The logged-in user's role, for repository calls that check permissions.
final currentRoleProvider = Provider<UserRole>(
  (ref) => ref.watch(currentUserProvider).role,
);

final permissionsProvider = Provider<Permissions>(
  (ref) => Permissions(ref.watch(currentRoleProvider)),
);

class AuthController extends AsyncNotifier<AuthState> {
  StreamSubscription<AppUser?>? _watch;

  @override
  Future<AuthState> build() async {
    ref.onDispose(_stopWatching);
    final users = ref.read(userRepositoryProvider);
    final store = ref.read(sessionStoreProvider);
    if (!await users.hasOwner()) return const AuthState.needsSetup();
    final id = store.read();
    if (id != null) {
      final user = await users.getById(id);
      if (user != null && user.isActive) {
        _startWatching(user);
        return AuthState.loggedIn(user);
      }
      await store.clear();
    }
    return const AuthState.loggedOut();
  }

  Future<void> setupOwner({
    required String displayName,
    required String username,
    required String password,
  }) async {
    final users = ref.read(userRepositoryProvider);
    if (await users.hasOwner()) {
      throw const DomainException('An Owner already exists');
    }
    final owner = await users.createUser(
      actingRole: UserRole.owner, // nobody is signed in during first-run setup
      username: username,
      displayName: displayName,
      password: password,
      role: UserRole.owner,
    );
    await _signIn(owner);
  }

  /// Throws a `DomainException` on bad credentials.
  Future<void> login(String username, String password) async {
    final user = await ref
        .read(userRepositoryProvider)
        .verifyCredentials(username, password);
    if (user == null) {
      throw const DomainException('Wrong username or password');
    }
    await _signIn(user);
  }

  Future<void> logout() async {
    _stopWatching();
    await ref.read(sessionStoreProvider).clear();
    state = const AsyncData(AuthState.loggedOut());
  }

  Future<void> _signIn(AppUser user) async {
    await ref.read(sessionStoreProvider).write(user.id);
    _startWatching(user);
    state = AsyncData(AuthState.loggedIn(user));
  }

  /// Follows the signed-in account, so deactivating or editing it (from
  /// another window, or by the Owner) takes effect without a restart.
  void _startWatching(AppUser user) {
    _stopWatching();
    _watch = ref.read(userRepositoryProvider).watchById(user.id).listen((
      fresh,
    ) {
      if (fresh == null || !fresh.isActive) {
        unawaited(logout());
      } else if (fresh.role != user.role ||
          fresh.displayName != user.displayName) {
        user = fresh;
        state = AsyncData(AuthState.loggedIn(fresh));
      }
    });
  }

  void _stopWatching() {
    unawaited(_watch?.cancel());
    _watch = null;
  }
}
