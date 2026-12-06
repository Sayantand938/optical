import '../../../core/core.dart';

class AppUser {
  const AppUser({
    required this.id,
    required this.username,
    required this.displayName,
    required this.role,
    required this.isActive,
  });

  final String id;
  final String username;
  final String displayName;
  final UserRole role;
  final bool isActive;

  bool get isOwner => role == UserRole.owner;
}
