import 'package:flutter_test/flutter_test.dart';
import 'package:optical/core/core.dart';
import 'package:optical/features/auth/auth.dart';

void main() {
  test('owner has every owner-only permission', () {
    const p = Permissions(UserRole.owner);
    expect(p.canManageUsers, isTrue);
    expect(p.canArchiveRecords, isTrue);
    expect(p.canEditOrDeletePayments, isTrue);
    expect(p.canMoveStatusBackwards, isTrue);
    expect(p.canEditDeliveredOrder, isTrue);
    expect(p.canAdjustDeliveredAt, isTrue);
    expect(p.canBackupRestore, isTrue);
    expect(p.canEditShopDetails, isTrue);
    expect(p.canViewRevenue, isTrue);
  });

  test('staff has none of the owner-only permissions', () {
    const p = Permissions(UserRole.staff);
    expect(p.canManageUsers, isFalse);
    expect(p.canArchiveRecords, isFalse);
    expect(p.canEditOrDeletePayments, isFalse);
    expect(p.canMoveStatusBackwards, isFalse);
    expect(p.canEditDeliveredOrder, isFalse);
    expect(p.canAdjustDeliveredAt, isFalse);
    expect(p.canBackupRestore, isFalse);
    expect(p.canEditShopDetails, isFalse);
    expect(p.canViewRevenue, isFalse);
  });

  test('staff can do day-to-day work', () {
    const p = Permissions(UserRole.staff);
    expect(p.canEditPeople, isTrue);
    expect(p.canCreateOrders, isTrue);
    expect(p.canRecordPayments, isTrue);
    expect(p.canAdvanceStatus, isTrue);
  });
}
