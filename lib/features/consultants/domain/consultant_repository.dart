import '../../../core/core.dart';
import 'consultant.dart';

abstract interface class ConsultantRepository {
  /// Active (non-archived) consultants, matching [query] against name or phone.
  Stream<List<Consultant>> watchAll({String query = ''});

  /// Orders per consultant id, archived orders excluded. Consultants with none
  /// are absent from the map.
  Stream<Map<String, int>> watchOrderCounts();

  /// Includes archived consultants so old orders can still show the name.
  Future<Consultant?> getById(String id);

  /// Like [getById], but emits again whenever the record changes.
  Stream<Consultant?> watchById(String id);

  /// Inserts or updates by `id`.
  Future<void> save(Consultant consultant);

  /// Active consultants with the same name (case-insensitive) and phone 1.
  Future<List<Consultant>> findDuplicates({
    required String fullName,
    required String phone,
    String? excludeId,
  });

  /// Soft delete. Owner-only. Throws a `DomainException` while an open order
  /// uses it.
  Future<void> archive(String id, UserRole role);
}
