import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/core.dart';
import '../../../core/ui/ui.dart';
import '../../auth/auth.dart';
import '../domain/order.dart';
import '../domain/order_detail_view.dart';
import '../domain/order_rules.dart';
import 'invoice_section.dart';
import 'order_detail_hero.dart';
import 'order_detail_view_provider.dart';
import 'order_dialogs.dart';
import 'order_fact_tiles.dart';
import 'order_payments.dart';
import 'order_progress.dart';
import 'order_providers.dart';
import 'prescription_summary.dart';
import 'status_chip.dart';

class OrderDetailPage extends ConsumerWidget {
  const OrderDetailPage({super.key, required this.orderId});
  final String orderId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final detail = ref.watch(orderDetailProvider(orderId));
    final role = ref.watch(currentRoleProvider);
    final back = IconButton(
      icon: const BackButtonIcon(),
      tooltip: 'Back',
      onPressed: () => context.canPop() ? context.pop() : context.go('/orders'),
    );
    return detail.when(
      loading: () => Scaffold(
        appBar: AppBar(leading: back, title: const Text('Order')),
        body: const Center(child: CircularProgressIndicator()),
      ),
      error: (e, _) => Scaffold(
        appBar: AppBar(leading: back, title: const Text('Order')),
        body: Center(child: Text('$e')),
      ),
      data: (d) {
        if (d == null) {
          return Scaffold(
            appBar: AppBar(leading: back, title: const Text('Order')),
            body: const EmptyState(
              icon: Icons.search_off,
              message: 'Order not found',
            ),
          );
        }
        // Looked up and worked out once; every part below reads it.
        final view = ref.watch(orderDetailViewProvider(d));
        final canEdit = OrderRules.canEdit(d.order.status, role);
        if (isWideLayout(context)) {
          return _WideDetail(
            view: view,
            onBack: () =>
                context.canPop() ? context.pop() : context.go('/orders'),
            onEdit: canEdit ? () => _edit(context, ref, d) : null,
          );
        }
        return Scaffold(
          appBar: AppBar(
            leading: back,
            title: Text(d.order.code),
            actions: [
              if (canEdit)
                IconButton(
                  tooltip: 'Edit order',
                  icon: const Icon(Icons.edit_outlined),
                  onPressed: () => _edit(context, ref, d),
                ),
            ],
          ),
          body: ContentWidth(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 40),
              children: [
                FadeSlideIn(child: OrderHero(view: view)),
                const SizedBox(height: 12),
                FadeSlideIn(
                  index: 1,
                  child: OrderFactTiles(view: view, fill: false),
                ),
                const SizedBox(height: 12),
                FadeSlideIn(
                  index: 2,
                  child: OrderProgressCard(view: view, narrow: true),
                ),
                const SizedBox(height: 12),
                FadeSlideIn(
                  index: 3,
                  child: OrderPrescriptionCard(order: d.order),
                ),
                const SizedBox(height: 12),
                FadeSlideIn(index: 4, child: OrderPayments(view: view)),
                const SizedBox(height: 12),
                FadeSlideIn(index: 5, child: OrderInvoiceCard(detail: d)),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _edit(BuildContext context, WidgetRef ref, OrderDetail d) async {
    final edit = await showEditOrderDialog(
      context,
      order: d.order,
      paid: d.paid,
    );
    if (edit == null || !context.mounted) return;
    await guarded(context, () async {
      await ref
          .read(orderRepositoryProvider)
          .updateDetails(
            d.order.id,
            orderDate: edit.orderDate,
            promisedDate: edit.promisedDate,
            totalAmount: edit.total,
            role: ref.read(currentRoleProvider),
          );
    });
  }
}

/// The order page on a wide window, as a bento: money and customer beside
/// the facts, then progress, then payments.
class _WideDetail extends StatelessWidget {
  const _WideDetail({
    required this.view,
    required this.onBack,
    required this.onEdit,
  });

  final OrderDetailView view;
  final VoidCallback onBack;
  final VoidCallback? onEdit;

  @override
  Widget build(BuildContext context) {
    final o = view.order;
    final theme = Theme.of(context);
    return Scaffold(
      body: ContentWidth(
        maxWidth: Sizes.desktopMax,
        child: ListView(
          padding: kDesktopPadding,
          children: [
            Row(
              spacing: 14,
              children: [
                IconButton.outlined(
                  tooltip: 'Back to orders',
                  onPressed: onBack,
                  icon: const Icon(Icons.arrow_back_rounded),
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Wrap(
                        spacing: 12,
                        runSpacing: 4,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Text(o.code, style: theme.textTheme.headlineMedium),
                          StatusChip(o.status),
                          if (view.overdue) const OverdueBadge(),
                        ],
                      ),
                      Text(
                        '${view.customer?.displayName ?? '…'} · placed '
                        '${formatDate(o.orderDate)}',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                if (onEdit != null)
                  OutlinedButton.icon(
                    onPressed: onEdit,
                    icon: const Icon(Icons.edit_outlined),
                    label: const Text('Edit'),
                  ),
              ],
            ),
            const SizedBox(height: 16),
            Column(
              spacing: 16,
              children: [
                IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: 16,
                    children: [
                      Expanded(
                        flex: 5,
                        child: FadeSlideIn(
                          child: OrderHero(view: view, wide: true),
                        ),
                      ),
                      Expanded(
                        flex: 7,
                        child: FadeSlideIn(
                          index: 1,
                          child: OrderFactTiles(view: view),
                        ),
                      ),
                    ],
                  ),
                ),
                FadeSlideIn(index: 2, child: OrderProgressCard(view: view)),
                FadeSlideIn(index: 3, child: OrderPrescriptionCard(order: o)),
                FadeSlideIn(index: 4, child: OrderPayments(view: view)),
                FadeSlideIn(
                  index: 5,
                  child: OrderInvoiceCard(detail: view.detail),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
