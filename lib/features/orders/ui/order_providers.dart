import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/core.dart';
import '../../auth/auth.dart';
import '../domain/order.dart';
import '../domain/order_summary.dart';
import '../domain/prescription.dart';

final orderListProvider = StreamProvider.autoDispose
    .family<List<OrderListItem>, OrderFilter>(
      (ref, filter) => ref.watch(orderRepositoryProvider).watchList(filter),
    );

/// The counts above the orders list, over every order (not the filtered
/// list). Null until the list has loaded.
final orderSummaryProvider = Provider.autoDispose<OrderSummary?>((ref) {
  final all = ref.watch(orderListProvider(const OrderFilter())).value;
  if (all == null) return null;
  return OrderSummary.of(all, ref.watch(todayProvider));
});

final orderDetailProvider = StreamProvider.autoDispose
    .family<OrderDetail?, String>(
      (ref, id) => ref.watch(orderRepositoryProvider).watchDetail(id),
    );

final orderPrescriptionProvider = StreamProvider.autoDispose
    .family<Prescription?, String>(
      (ref, id) => ref.watch(prescriptionRepositoryProvider).watchForOrder(id),
    );

final userByIdProvider = FutureProvider.autoDispose.family<AppUser?, String>(
  (ref, id) => ref.watch(userRepositoryProvider).getById(id),
);
