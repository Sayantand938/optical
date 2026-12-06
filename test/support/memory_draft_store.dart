import 'package:optical/features/orders/orders.dart';

/// A draft store that lives only in memory, for tests.
class MemoryDraftStore implements OrderDraftStore {
  OrderDraft? _draft;

  @override
  OrderDraft? read() => _draft;

  @override
  Future<void> write(OrderDraft draft) async =>
      _draft = draft.isEmpty ? null : draft;

  @override
  Future<void> clear() async => _draft = null;
}
