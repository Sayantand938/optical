import '../../../core/core.dart';

/// What each role may do. Everything not listed as owner-only is open to
/// Staff too (see the "Roles and auth" section of the spec).
class Permissions {
  const Permissions(this.role);
  final UserRole role;

  bool get _owner => role == UserRole.owner;

  bool get canManageUsers => _owner;
  bool get canArchiveRecords => _owner;
  bool get canEditOrDeletePayments => _owner;
  bool get canMoveStatusBackwards => _owner;
  bool get canEditDeliveredOrder => _owner;
  bool get canAdjustDeliveredAt => _owner;
  bool get canBackupRestore => _owner;
  bool get canEditShopDetails => _owner;
  bool get canViewRevenue => _owner;

  bool get canEditPeople => true; // customers and consultants
  bool get canCreateOrders => true;
  bool get canRecordPayments => true;
  bool get canAdvanceStatus => true;
}
