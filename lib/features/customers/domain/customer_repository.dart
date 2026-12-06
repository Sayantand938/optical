import '../../../core/core.dart';
import 'customer.dart';

abstract interface class CustomerRepository {
  /// Active (non-archived) customers, matching [query] against name or phone.
  Stream<List<Customer>> watchAll({String query = ''});

  /// Orders per customer id, archived orders excluded. Customers with none are
  /// absent from the map.
  Stream<Map<String, int>> watchOrderCounts();

  /// Includes archived customers so old orders can still show the name.
  Future<Customer?> getById(String id);

  /// Like [getById], but emits again whenever the record changes.
  Stream<Customer?> watchById(String id);

  /// Inserts or updates by `id`.
  Future<void> save(Customer customer);

  /// Active customers with the same name (case-insensitive) and phone 1.
  Future<List<Customer>> findDuplicates({
    required String fullName,
    required String phone,
    String? excludeId,
  });

  /// Soft delete. Owner-only. Throws a `DomainException` while an open order
  /// uses it.
  Future<void> archive(String id, UserRole role);
}
