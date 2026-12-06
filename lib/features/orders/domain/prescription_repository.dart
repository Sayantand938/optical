import '../../../core/core.dart';
import 'prescription.dart';

/// The eye test of an order. Rule violations throw `DomainException`.
abstract interface class PrescriptionRepository {
  /// Emits `null` while the order has none.
  Stream<Prescription?> watchForOrder(String orderId);

  Future<Prescription?> getForOrder(String orderId);

  /// Stores [prescription] as the order's one prescription. An empty one
  /// removes it instead. Allowed whenever the order itself may be edited
  /// (`OrderRules.canEdit`).
  Future<void> save(String orderId, Prescription prescription, UserRole role);
}
