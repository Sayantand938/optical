import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/core.dart';
import '../../consultants/consultants.dart';
import '../../customers/customers.dart';
import '../domain/order.dart';
import '../domain/order_detail_view.dart';

/// The order page's data, looked up and worked out once for the whole page
/// (hero, fact tiles, header), whichever layout is showing.
final orderDetailViewProvider = Provider.autoDispose
    .family<OrderDetailView, OrderDetail>((ref, detail) {
      final consultantId = detail.order.consultantId;
      return OrderDetailView(
        detail: detail,
        today: ref.watch(todayProvider),
        customer: ref
            .watch(customerByIdProvider(detail.order.customerId))
            .value,
        consultant: consultantId == null
            ? null
            : ref.watch(consultantByIdProvider(consultantId)).value,
      );
    });
