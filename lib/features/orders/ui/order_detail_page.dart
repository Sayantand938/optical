import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/core.dart';
import '../../../core/ui/ui.dart';
import '../../auth/auth.dart';
import '../../consultants/consultants.dart';
import '../../customers/customers.dart';
import '../domain/order.dart';
import '../domain/order_labels.dart';
import '../domain/order_rules.dart';
import 'order_dialogs.dart';
import 'order_providers.dart';
import 'status_chip.dart';
import 'status_visuals.dart';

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
      data: (d) => d == null
          ? Scaffold(
              appBar: AppBar(leading: back, title: const Text('Order')),
              body: const EmptyState(
                icon: Icons.search_off,
                message: 'Order not found',
              ),
            )
          : isWideLayout(context)
          ? _WideDetail(
              detail: d,
              onBack: () =>
                  context.canPop() ? context.pop() : context.go('/orders'),
              onEdit: OrderRules.canEdit(d.order.status, role)
                  ? () => _edit(context, ref, d)
                  : null,
            )
          : Scaffold(
              appBar: AppBar(
                leading: back,
                title: Text(d.order.code),
                actions: [
                  if (OrderRules.canEdit(d.order.status, role))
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
                    FadeSlideIn(child: _Hero(detail: d)),
                    const SizedBox(height: 14),
                    FadeSlideIn(index: 1, child: _StatusActions(detail: d)),
                    const SizedBox(height: 14),
                    FadeSlideIn(index: 2, child: _Details(detail: d)),
                    const SizedBox(height: 14),
                    FadeSlideIn(index: 3, child: _Payments(detail: d)),
                  ],
                ),
              ),
            ),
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

class _Hero extends ConsumerWidget {
  const _Hero({required this.detail, this.wide = false});
  final OrderDetail detail;

  /// Wide page: the page header already shows the code and status, and the
  /// progress has its own tile, so the hero keeps just customer and money.
  final bool wide;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final o = detail.order;
    final theme = Theme.of(context);
    final oc = context.oc;
    final overdue = OrderRules.isOverdue(o, DateTime.now());
    final customer = ref.watch(customerByIdProvider(o.customerId)).value;
    final cancelled = o.status == OrderStatus.cancelled;
    final balance = detail.balance;
    final settled = !cancelled && balance <= 0;
    final fraction = o.totalAmount == 0 ? 0.0 : detail.paid / o.totalAmount;
    final muted = oc.onHero.withValues(alpha: 0.68);

    return HeroPanel(
      padding: const EdgeInsets.fromLTRB(22, 20, 22, 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 18,
        children: [
          if (wide)
            Text(
              'CUSTOMER',
              style: theme.textTheme.labelMedium?.copyWith(
                color: oc.glint,
                letterSpacing: 1.4,
                fontWeight: FontWeight.w800,
              ),
            )
          else
            Row(
              spacing: 8,
              children: [
                Expanded(
                  child: Text(
                    o.code,
                    style: theme.textTheme.labelLarge?.copyWith(
                      color: oc.glint,
                      letterSpacing: 1.4,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                if (overdue) const OverdueBadge(),
                StatusChip(o.status, onDark: true),
              ],
            ),
          GestureDetector(
            onTap: () => context.push('/customers/${o.customerId}'),
            behavior: HitTestBehavior.opaque,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 2,
              children: [
                Text(
                  customer?.displayName ?? '…',
                  style: theme.textTheme.headlineSmall?.copyWith(
                    color: oc.onHero,
                  ),
                ),
                if (customer != null)
                  Text(
                    '${customer.phone1}  ·  View customer',
                    style: theme.textTheme.bodySmall?.copyWith(color: muted),
                  ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                cancelled
                    ? 'Order total (cancelled)'
                    : settled
                    ? 'Paid in full'
                    : 'Balance due',
                style: theme.textTheme.labelMedium?.copyWith(color: muted),
              ),
              CountUp(
                value: cancelled || settled ? o.totalAmount : balance,
                format: formatInr,
                style: theme.textTheme.headlineLarge?.copyWith(
                  fontSize: 44,
                  letterSpacing: -1.8,
                  color: cancelled
                      ? muted
                      : settled
                      ? oc.glint
                      : oc.onHero,
                  decoration: cancelled ? TextDecoration.lineThrough : null,
                  decorationColor: muted,
                ),
              ),
            ],
          ),
          Column(
            spacing: 8,
            children: [
              PaidBar(fraction: fraction, onDark: true),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _Fig('Paid', formatInr(detail.paid), muted, oc.onHero),
                  _Fig(
                    'Total',
                    formatInr(o.totalAmount),
                    muted,
                    oc.onHero,
                    end: true,
                  ),
                ],
              ),
            ],
          ),
          if (!wide)
            Container(
              padding: const EdgeInsets.fromLTRB(8, 14, 8, 12),
              decoration: ShapeDecoration(
                color: Colors.white.withValues(alpha: 0.08),
                shape: squircle(Radii.large),
              ),
              child: StatusTrack(status: o.status, onDark: true),
            ),
        ],
      ),
    );
  }
}

class _Fig extends StatelessWidget {
  const _Fig(
    this.label,
    this.value,
    this.muted,
    this.strong, {
    this.end = false,
  });
  final String label;
  final String value;
  final Color muted;
  final Color strong;
  final bool end;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: end
          ? CrossAxisAlignment.end
          : CrossAxisAlignment.start,
      children: [
        Text(label, style: theme.textTheme.labelSmall?.copyWith(color: muted)),
        Text(
          value,
          style: theme.textTheme.titleSmall?.copyWith(
            color: strong,
            fontFeatures: tabularFigures,
          ),
        ),
      ],
    );
  }
}

class _Details extends ConsumerWidget {
  const _Details({required this.detail});
  final OrderDetail detail;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final o = detail.order;
    final consultant = o.consultantId == null
        ? null
        : ref.watch(consultantByIdProvider(o.consultantId!)).value;
    final canAdjustDelivered = ref
        .watch(permissionsProvider)
        .canAdjustDeliveredAt;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: cardDecoration(context),
      child: Column(
        children: [
          _Line(
            icon: Icons.medical_services_outlined,
            label: 'Consultant',
            value: o.consultantId == null
                ? 'None'
                : consultant == null
                ? '…'
                : consultant.displayName,
          ),
          _Line(
            icon: Icons.event_outlined,
            label: 'Order date',
            value: formatDate(o.orderDate),
          ),
          _Line(
            icon: Icons.event_available_outlined,
            label: 'Promised date',
            value: o.promisedDate == null
                ? 'Not set'
                : formatDate(o.promisedDate!),
          ),
          if (o.deliveredAt != null)
            _Line(
              icon: Icons.check_circle_outline_rounded,
              label: 'Delivered',
              value: formatDate(o.deliveredAt!),
              trailing: canAdjustDelivered
                  ? IconButton(
                      tooltip: 'Adjust delivery date',
                      icon: const Icon(Icons.edit_calendar_outlined),
                      onPressed: () => _adjustDelivered(context, ref, o),
                    )
                  : null,
            ),
        ],
      ),
    );
  }
}

Future<void> _adjustDelivered(
  BuildContext context,
  WidgetRef ref,
  Order o,
) async {
  final picked = await showDatePicker(
    context: context,
    initialDate: o.deliveredAt!,
    firstDate: o.orderDate,
    lastDate: DateTime.now().add(const Duration(days: 1)),
  );
  if (picked == null || !context.mounted) return;
  await guarded(context, () async {
    await ref
        .read(orderRepositoryProvider)
        .setDeliveredAt(o.id, picked, ref.read(currentRoleProvider));
  });
}

class _Line extends StatelessWidget {
  const _Line({
    required this.icon,
    required this.label,
    required this.value,
    this.trailing,
  });
  final IconData icon;
  final String label;
  final String value;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final muted = Theme.of(context).colorScheme.onSurfaceVariant;
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 48),
      child: Row(
        children: [
          Icon(icon, size: 20, color: muted),
          const SizedBox(width: 12),
          SizedBox(
            width: 108,
            child: Text(label, style: TextStyle(color: muted)),
          ),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
          ?trailing,
        ],
      ),
    );
  }
}

class _StatusActions extends ConsumerWidget {
  const _StatusActions({required this.detail, this.compact = false});
  final OrderDetail detail;

  /// Three icon buttons (back, forward, cancel) for a slim row.
  final bool compact;

  Future<void> _move(
    BuildContext context,
    WidgetRef ref,
    OrderStatus to,
  ) async {
    final o = detail.order;
    if (to == OrderStatus.cancelled) {
      final ok = await confirm(
        context,
        title: 'Cancel ${o.code}?',
        message:
            'A cancelled order cannot be changed again. Payments already '
            'recorded stay in the ledger; any refund is handled outside the app.',
        confirmLabel: 'Cancel order',
      );
      if (!ok || !context.mounted) return;
    } else if (to == OrderStatus.delivered && detail.balance > 0) {
      final ok = await confirm(
        context,
        title: 'Balance pending',
        message:
            '${formatInr(detail.balance)} is still unpaid. Mark as Delivered anyway?',
        confirmLabel: 'Deliver',
      );
      if (!ok || !context.mounted) return;
    }
    await guarded(context, () async {
      await ref
          .read(orderRepositoryProvider)
          .changeStatus(o.id, to, ref.read(currentRoleProvider));
    });
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final role = ref.watch(currentRoleProvider);
    final status = detail.order.status;
    final next = OrderRules.next(status);
    final prev = OrderRules.previous(status);
    final canNext =
        next != null && OrderRules.canTransition(status, next, role);
    final canBack =
        prev != null && OrderRules.canTransition(status, prev, role);
    final canCancel = OrderRules.canTransition(
      status,
      OrderStatus.cancelled,
      role,
    );
    if (!canNext && !canBack && !canCancel) return const SizedBox.shrink();
    if (compact) {
      final error = Theme.of(context).colorScheme.error;
      // Always the same three buttons in the same places; the ones that do
      // not apply are dimmed instead of removed.
      return Row(
        mainAxisSize: MainAxisSize.min,
        spacing: 8,
        children: [
          IconButton.outlined(
            tooltip: canBack ? 'Back to ${prev.label}' : null,
            icon: const Icon(Icons.arrow_back_rounded),
            onPressed: canBack ? () => _move(context, ref, prev) : null,
          ),
          IconButton.filled(
            tooltip: canNext ? 'Move to ${next.label}' : null,
            icon: const Icon(Icons.arrow_forward_rounded),
            onPressed: canNext ? () => _move(context, ref, next) : null,
          ),
          IconButton.outlined(
            tooltip: canCancel ? 'Cancel order' : null,
            style: IconButton.styleFrom(foregroundColor: error),
            icon: const Icon(Icons.close_rounded),
            onPressed: canCancel
                ? () => _move(context, ref, OrderStatus.cancelled)
                : null,
          ),
        ],
      );
    }
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        if (canNext)
          FilledButton.icon(
            icon: const Icon(Icons.arrow_forward),
            label: Text('Move to ${next.label}'),
            onPressed: () => _move(context, ref, next),
          ),
        if (canBack)
          OutlinedButton.icon(
            icon: const Icon(Icons.arrow_back),
            label: Text('Back to ${prev.label}'),
            onPressed: () => _move(context, ref, prev),
          ),
        if (canCancel)
          TextButton.icon(
            style: TextButton.styleFrom(
              foregroundColor: Theme.of(context).colorScheme.error,
            ),
            icon: const Icon(Icons.block),
            label: const Text('Cancel order'),
            onPressed: () => _move(context, ref, OrderStatus.cancelled),
          ),
      ],
    );
  }
}

class _Payments extends ConsumerWidget {
  const _Payments({required this.detail});
  final OrderDetail detail;

  Future<void> _add(BuildContext context, WidgetRef ref) async {
    final draft = await showPaymentDialog(context, maxAmount: detail.balance);
    if (draft == null || !context.mounted) return;
    await guarded(context, () async {
      await ref
          .read(orderRepositoryProvider)
          .addPayment(detail.order.id, draft, ref.read(currentUserProvider).id);
    });
  }

  Future<void> _edit(BuildContext context, WidgetRef ref, Payment p) async {
    final draft = await showPaymentDialog(
      context,
      maxAmount: detail.balance + p.amount,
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
    final open = OrderRules.canRecordPayment(detail.order.status);
    final canAdd = open && perms.canRecordPayments && detail.balance > 0;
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
          if (detail.payments.isEmpty)
            Padding(
              padding: const EdgeInsets.fromLTRB(0, 10, 8, 8),
              child: Text(
                'No payments recorded',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
            ),
          for (var i = 0; i < detail.payments.length; i++)
            _PaymentRow(
              payment: detail.payments[i],
              last: i == detail.payments.length - 1,
              menu: canChange
                  ? PopupMenuButton<String>(
                      tooltip: 'Payment options',
                      onSelected: (a) => a == 'edit'
                          ? _edit(context, ref, detail.payments[i])
                          : _delete(context, ref, detail.payments[i]),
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

IconData _methodIcon(PaymentMethod m) => switch (m) {
  PaymentMethod.cash => Icons.payments_outlined,
  PaymentMethod.upi => Icons.qr_code_2_rounded,
  PaymentMethod.card => Icons.credit_card_rounded,
  PaymentMethod.bankTransfer => Icons.account_balance_outlined,
};

/// One payment on a vertical timeline.
class _PaymentRow extends ConsumerWidget {
  const _PaymentRow({required this.payment, required this.last, this.menu});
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
                    _methodIcon(payment.method),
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

/// The order page on a wide window, as a bento: money and customer beside
/// the facts, then progress, then payments.
class _WideDetail extends ConsumerWidget {
  const _WideDetail({
    required this.detail,
    required this.onBack,
    required this.onEdit,
  });

  final OrderDetail detail;
  final VoidCallback onBack;
  final VoidCallback? onEdit;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final o = detail.order;
    final theme = Theme.of(context);
    final customer = ref.watch(customerByIdProvider(o.customerId)).value;
    final overdue = OrderRules.isOverdue(o, DateTime.now());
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
                          if (overdue) const OverdueBadge(),
                        ],
                      ),
                      Text(
                        '${customer?.displayName ?? '…'} · placed '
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
                          child: _Hero(detail: detail, wide: true),
                        ),
                      ),
                      Expanded(
                        flex: 7,
                        child: FadeSlideIn(
                          index: 1,
                          child: _FactTiles(detail: detail),
                        ),
                      ),
                    ],
                  ),
                ),
                FadeSlideIn(index: 2, child: _ProgressCard(detail: detail)),
                FadeSlideIn(index: 3, child: _Payments(detail: detail)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Consultant and dates as tiles, two to a row, filling the height given.
class _FactTiles extends ConsumerWidget {
  const _FactTiles({required this.detail});
  final OrderDetail detail;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final o = detail.order;
    final scheme = Theme.of(context).colorScheme;
    final consultant = o.consultantId == null
        ? null
        : ref.watch(consultantByIdProvider(o.consultantId!)).value;
    final canAdjust = ref.watch(permissionsProvider).canAdjustDeliveredAt;
    final due = dueLabel(o, DateTime.now());

    Widget text(String t, {bool dim = false}) => FittedBox(
      fit: BoxFit.scaleDown,
      alignment: Alignment.centerLeft,
      child: Text(
        t,
        maxLines: 1,
        style: dim ? TextStyle(color: scheme.onSurfaceVariant) : null,
      ),
    );

    final tiles = <Widget>[
      StatCard(
        label: 'Consultant',
        icon: Icons.medical_services_outlined,
        value: text(
          o.consultantId == null ? 'None' : consultant?.displayName ?? '…',
          dim: o.consultantId == null,
        ),
        hint: consultant?.role.label,
      ),
      StatCard(
        label: 'Order date',
        icon: Icons.event_outlined,
        value: text(formatDate(o.orderDate)),
      ),
      StatCard(
        label: 'Promised date',
        icon: Icons.event_available_outlined,
        tint: due.late ? scheme.error : null,
        value: text(
          o.promisedDate == null ? 'Not set' : formatDate(o.promisedDate!),
          dim: o.promisedDate == null,
        ),
        hint: due.sub,
      ),
      if (o.deliveredAt != null)
        StatCard(
          label: 'Delivered',
          icon: Icons.check_circle_outline_rounded,
          value: text(formatDate(o.deliveredAt!)),
          trailing: canAdjust
              ? IconButton(
                  tooltip: 'Adjust delivery date',
                  color: scheme.onSurfaceVariant,
                  icon: const Icon(Icons.edit_calendar_outlined),
                  onPressed: () => _adjustDelivered(context, ref, o),
                )
              : null,
        ),
    ];

    final rows = <Widget>[];
    for (var i = 0; i < tiles.length; i += 2) {
      final pair = tiles.sublist(i, (i + 2).clamp(0, tiles.length));
      rows.add(
        Expanded(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 12,
            children: [
              for (var j = 0; j < pair.length; j++)
                Expanded(
                  flex: pair.length == 2
                      ? ((i ~/ 2).isEven ? [3, 2][j] : [2, 3][j])
                      : 1,
                  child: pair[j],
                ),
            ],
          ),
        ),
      );
    }
    return Column(spacing: 12, children: rows);
  }
}

/// Where the order stands, as one slim row: the checklist, then the buttons.
class _ProgressCard extends StatelessWidget {
  const _ProgressCard({required this.detail});
  final OrderDetail detail;

  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
    decoration: cardDecoration(context),
    child: Row(
      spacing: 32,
      children: [
        Expanded(child: _StatusChecklist(status: detail.order.status)),
        _StatusActions(detail: detail, compact: true),
      ],
    ),
  );
}

/// The steps of an order as a to-do list: ticked when done, ringed when
/// current, empty when still to come. A cancelled order has none ticked.
class _StatusChecklist extends StatelessWidget {
  const _StatusChecklist({required this.status});
  final OrderStatus status;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final chain = OrderRules.chain;
    final cancelled = status == OrderStatus.cancelled;
    final current = chain.indexOf(status);
    // Delivered is the last step: once reached, everything is done.
    final finished = status == OrderStatus.delivered;
    return Row(
      children: [
        for (var i = 0; i < chain.length; i++)
          Expanded(
            child: Row(
              spacing: 10,
              children: [
                _StepMark(
                  done: !cancelled && (i < current || finished),
                  current: !cancelled && i == current && !finished,
                ),
                Flexible(
                  child: Text(
                    chain[i].label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      fontWeight: !cancelled && i == current
                          ? FontWeight.w700
                          : FontWeight.w500,
                      color: cancelled
                          ? scheme.onSurfaceVariant.withValues(alpha: 0.6)
                          : i <= current
                          ? scheme.onSurface
                          : scheme.onSurfaceVariant,
                    ),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

class _StepMark extends StatelessWidget {
  const _StepMark({required this.done, required this.current});
  final bool done;
  final bool current;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      width: 24,
      height: 24,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: done ? scheme.primary : null,
        border: done
            ? null
            : Border.all(
                color: current ? scheme.primary : scheme.outlineVariant,
                width: 2,
              ),
      ),
      child: done
          ? Icon(Icons.check_rounded, size: 16, color: scheme.onPrimary)
          : current
          ? Container(
              width: 8,
              height: 8,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: scheme.primary,
              ),
            )
          : null,
    );
  }
}
