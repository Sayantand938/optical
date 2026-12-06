import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/core.dart';
import '../../auth/auth.dart';
import '../domain/order.dart';

final orderListProvider = StreamProvider.autoDispose
    .family<List<OrderListItem>, OrderFilter>(
      (ref, filter) => ref.watch(orderRepositoryProvider).watchList(filter),
    );

final orderDetailProvider = StreamProvider.autoDispose
    .family<OrderDetail?, String>(
      (ref, id) => ref.watch(orderRepositoryProvider).watchDetail(id),
    );

final userByIdProvider = FutureProvider.autoDispose.family<AppUser?, String>(
  (ref, id) => ref.watch(userRepositoryProvider).getById(id),
);
