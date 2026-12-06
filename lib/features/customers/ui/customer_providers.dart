import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/core.dart';
import '../domain/customer.dart';

final customersProvider = StreamProvider.autoDispose
    .family<List<Customer>, String>(
      (ref, query) =>
          ref.watch(customerRepositoryProvider).watchAll(query: query),
    );

/// How many orders each customer has, for the customers table.
final customerOrderCountsProvider =
    StreamProvider.autoDispose<Map<String, int>>(
      (ref) => ref.watch(customerRepositoryProvider).watchOrderCounts(),
    );

final customerByIdProvider = StreamProvider.autoDispose
    .family<Customer?, String>(
      (ref, id) => ref.watch(customerRepositoryProvider).watchById(id),
    );
