import 'package:drift/drift.dart';

import '../../../core/core.dart';
import '../../../core/database/database.dart';
import '../domain/app_user.dart';
import '../domain/permissions.dart';
import '../domain/user_repository.dart';
import 'password_hasher.dart';

class DriftUserRepository implements UserRepository {
  DriftUserRepository(this._db, this._hasher, {DateTime Function()? clock})
    : _now = clock ?? DateTime.now;

  final AppDatabase _db;
  final PasswordHasher _hasher;
  final DateTime Function() _now;

  static String _normalize(String username) => username.trim().toLowerCase();

  static void _requireOwner(UserRole role) {
    if (!Permissions(role).canManageUsers) {
      throw const DomainException('Only the Owner can manage users');
    }
  }

  static AppUser _toUser(UserRow r) => AppUser(
    id: r.id,
    username: r.username,
    displayName: r.displayName,
    role: r.role,
    isActive: r.isActive,
  );

  @override
  Future<bool> hasOwner() async {
    final row =
        await (_db.select(_db.users)
              ..where((u) => u.role.equalsValue(UserRole.owner))
              ..limit(1))
            .getSingleOrNull();
    return row != null;
  }

  @override
  Future<AppUser> createUser({
    required UserRole actingRole,
    required String username,
    required String displayName,
    required String password,
    required UserRole role,
  }) async {
    _requireOwner(actingRole);
    final name = _normalize(username);
    final taken = await (_db.select(
      _db.users,
    )..where((u) => u.username.equals(name))).getSingleOrNull();
    if (taken != null) throw const DomainException('Username is already taken');
    final hash = await _hasher.hash(password);
    final row = await _db
        .into(_db.users)
        .insertReturning(
          UsersCompanion.insert(
            username: name,
            displayName: displayName.trim(),
            passwordHash: hash,
            role: role,
          ),
        );
    return _toUser(row);
  }

  @override
  Future<AppUser?> verifyCredentials(String username, String password) async {
    final row = await (_db.select(
      _db.users,
    )..where((u) => u.username.equals(_normalize(username)))).getSingleOrNull();
    if (row == null || !row.isActive || row.deletedAt != null) return null;
    final ok = await _hasher.verify(password, row.passwordHash);
    return ok ? _toUser(row) : null;
  }

  @override
  Future<AppUser?> getById(String id) async {
    final row = await (_db.select(
      _db.users,
    )..where((u) => u.id.equals(id))).getSingleOrNull();
    return row == null ? null : _toUser(row);
  }

  @override
  Stream<AppUser?> watchById(String id) =>
      (_db.select(_db.users)..where((u) => u.id.equals(id)))
          .watchSingleOrNull()
          .map((r) => r == null ? null : _toUser(r));

  @override
  Stream<List<AppUser>> watchAll() {
    final q = _db.select(_db.users)
      ..orderBy([
        (u) => OrderingTerm.asc(u.displayName.collate(Collate.noCase)),
      ]);
    return q.watch().map((rows) => rows.map(_toUser).toList());
  }

  @override
  Future<void> resetPassword(
    String userId,
    String newPassword, {
    required UserRole actingRole,
  }) async {
    _requireOwner(actingRole);
    final hash = await _hasher.hash(newPassword);
    await (_db.update(_db.users)..where((u) => u.id.equals(userId))).write(
      UsersCompanion(passwordHash: Value(hash), updatedAt: Value(_now())),
    );
  }

  @override
  Future<void> setActive({
    required UserRole actingRole,
    required String actingUserId,
    required String userId,
    required bool active,
  }) async {
    _requireOwner(actingRole);
    if (!active) {
      if (actingUserId == userId) {
        throw const DomainException('You cannot deactivate yourself');
      }
      final target = await getById(userId);
      if (target != null && target.isOwner) {
        final owners =
            await (_db.select(_db.users)..where(
                  (u) =>
                      u.role.equalsValue(UserRole.owner) &
                      u.isActive.equals(true),
                ))
                .get();
        if (owners.length <= 1) {
          throw const DomainException(
            'There must be at least one active Owner',
          );
        }
      }
    }
    await (_db.update(_db.users)..where((u) => u.id.equals(userId))).write(
      UsersCompanion(isActive: Value(active), updatedAt: Value(_now())),
    );
  }
}
