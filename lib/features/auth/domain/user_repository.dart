import '../../../core/core.dart';
import 'app_user.dart';

abstract interface class UserRepository {
  Future<bool> hasOwner();

  /// Owner-only. First-run setup and dev seeding pass `UserRole.owner`, since
  /// no one is signed in yet. Throws a `DomainException` for any other role.
  Future<AppUser> createUser({
    required UserRole actingRole,
    required String username,
    required String displayName,
    required String password,
    required UserRole role,
  });

  /// Returns the user when the credentials match an **active** account.
  Future<AppUser?> verifyCredentials(String username, String password);

  /// Includes deactivated users, so old records can still show their name.
  Future<AppUser?> getById(String id);

  /// Like [getById], but emits again whenever the account changes.
  Stream<AppUser?> watchById(String id);

  Stream<List<AppUser>> watchAll();

  /// Owner-only.
  Future<void> resetPassword(
    String userId,
    String newPassword, {
    required UserRole actingRole,
  });

  /// Owner-only. Throws a `DomainException` if [actingUserId] tries to
  /// deactivate themselves or the last active Owner.
  Future<void> setActive({
    required UserRole actingRole,
    required String actingUserId,
    required String userId,
    required bool active,
  });
}
