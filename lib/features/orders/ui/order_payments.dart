import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/core.dart';
import '../../../core/ui/ui.dart';
import '../../auth/auth.dart';
import '../domain/order.dart';
import '../domain/order_detail_view.dart';
import '../domain/order_rules.dart';
import 'order_dialogs.dart';
import 'order_providers.dart';
import 'status_visuals.dart';

class OrderPayments extends ConsumerWidget {
  const OrderPayments({super.key, required this.view});
  final OrderDetailView view;

  Future<void> _add(BuildContext context, WidgetRef ref) async {
    final draft = await showPaymentDialog(context, maxAmount: view.balance);
    if (draft == null || !context.mounted) return;
    await guarded(context, () async {
      await ref
          .read(orderRepositoryProvider)
          .addPayment(view.order.id, draft, ref.read(currentUserProvider).id);
    });
  }

  Future<void> _edit(BuildContext context, WidgetRef ref, Payment p) async {
    final draft = await showPaymentDialog(
      context,
      maxAmount: view.balance + p.amount,
      initial: p,
    );
    if (draft == null || !context.mounted) return;
    await guarded(context, () async {
      await ref
          .read(orderRepositoryProvider)
          .updatePayment(p.id, draft, ref.read(currentRoleProvider));
    });
  }

  Future<void> _delete(BuildContext context, WidgetRef ref, Payment p) async {
    final ok = await confirm(
      context,
      title: 'Delete payment?',
      message:
          '${formatInr(p.amount)} on ${formatDate(p.paidAt)} will be removed from the ledger.',
      confirmLabel: 'Delete',
    );
    if (!ok || !context.mounted) return;
    await guarded(context, () async {
      await ref
          .read(orderRepositoryProvider)
          .deletePayment(p.id, ref.read(currentRoleProvider));
    });
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final perms = ref.watch(permissionsProvider);
    final open = OrderRules.canRecordPayment(view.order.status);
    final canAdd = open && perms.canRecordPayments && view.balance > 0;
    final canChange = open && perms.canEditOrDeletePayments;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 8, 8, 12),
      decoration: cardDecoration(context),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text('Payments', style: theme.textTheme.titleMedium),
              ),
              if (canAdd)
                FilledButton.tonalIcon(
                  style: FilledButton.styleFrom(minimumSize: const Size(0, 42)),
                  icon: const Icon(Icons.add_rounded),
                  label: const Text('Record payment'),
                  onPressed: () => _add(context, ref),
                ),
            ],
          ),
          if (view.payments.isEmpty)
            Padding(
              padding: const EdgeInsets.fromLTRB(0, 10, 8, 8),
              child: Text(
                'No payments recorded',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
            ),
          for (var i = 0; i < view.payments.length; i++)
            PaymentRow(
              payment: view.payments[i],
              last: i == view.payments.length - 1,
              menu: canChange
                  ? PopupMenuButton<String>(
                      tooltip: 'Payment options',
                      onSelected: (a) => a == 'edit'
                          ? _edit(context, ref, view.payments[i])
                          : _delete(context, ref, view.payments[i]),
                      itemBuilder: (_) => const [
                        PopupMenuItem(value: 'edit', child: Text('Edit')),
                        PopupMenuItem(value: 'delete', child: Text('Delete')),
                      ],
                    )
                  : null,
            ),
        ],
      ),
    );
  }
}

/// One payment on a vertical timeline.
class PaymentRow extends ConsumerWidget {
  const PaymentRow({
    super.key,
    required this.payment,
    required this.last,
    this.menu,
  });
  final Payment payment;
  final bool last;
  final Widget? menu;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final name =
        ref.watch(userByIdProvider(payment.receivedBy)).value?.displayName ??
        '…';
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            width: 40,
            child: Column(
              children: [
                const SizedBox(height: 10),
                Container(
                  width: 32,
                  height: 32,
                  decoration: ShapeDecoration(
                    color: scheme.primaryContainer,
                    shape: squircle(11),
                  ),
                  child: Icon(
                    paymentMethodIcon(payment.method),
                    size: 17,
                    color: scheme.onPrimaryContainer,
                  ),
                ),
                if (!last)
                  Expanded(
                    child: Container(
                      width: 2,
                      margin: const EdgeInsets.symmetric(vertical: 4),
                      color: scheme.outlineVariant,
                    ),
                  ),
              ],
            ),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(4, 10, 0, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    formatInr(payment.amount),
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontFeatures: tabularFigures,
                    ),
                  ),
                  Text(
                    '${payment.method.label} · ${formatDate(payment.paidAt)} · $name',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (menu != null) Align(alignment: Alignment.topCenter, child: menu),
        ],
      ),
    );
  }
}
