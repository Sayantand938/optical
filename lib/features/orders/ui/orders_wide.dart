import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/core.dart';
import '../../../core/ui/ui.dart';
import '../../auth/auth.dart';
import '../domain/order.dart';
import '../domain/order_labels.dart';
import '../domain/order_rules.dart';
import '../domain/order_summary.dart';
import 'order_providers.dart';
import 'status_chip.dart';
import 'status_visuals.dart';

const _cols = [
  Col.flex(3, min: 190),
  Col.fixed(92),
  Col.fixed(132),
  Col.fixed(140),
  Col.flex(2.4, min: 180),
  Col.fixed(16),
];

/// The orders page on a wide window: summary cards, filters and a table.
class WideOrdersView extends ConsumerWidget {
  const WideOrdersView({
    super.key,
    required this.filter,
    required this.onFilter,
  });

  final OrderFilter filter;
  final ValueChanged<OrderFilter> onFilter;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final all = ref.watch(orderListProvider(const OrderFilter())).value;
    final shown = ref.watch(orderListProvider(filter));
    final perms = ref.watch(permissionsProvider);
    final now = ref.watch(todayProvider);
    final summary = OrderSummary.of(all ?? const [], now);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Scaffold(
      body: ContentWidth(
        maxWidth: Sizes.desktopMax,
        child: ListView(
          padding: kDesktopPadding,
          children: [
            PageHeader(
              title: 'Orders',
              subtitle: '${summary.total} orders · newest first',
            ),
            const SizedBox(height: 20),
            FadeSlideIn(
              child: Row(
                spacing: 12,
                children: [
                  Expanded(
                    child: StatCard(
                      label: 'Open orders',
                      value: CountUp(value: summary.open, format: (v) => '$v'),
                      hint: 'Not yet delivered',
                    ),
                  ),
                  Expanded(
                    child: StatCard(
                      label: 'Overdue',
                      value: CountUp(
                        value: summary.overdue,
                        format: (v) => '$v',
                      ),
                      hint: 'Past promised date',
                      tint: summary.overdue > 0 ? scheme.error : null,
                    ),
                  ),
                  Expanded(
                    child: StatCard(
                      label: 'Ready to collect',
                      value: CountUp(value: summary.ready, format: (v) => '$v'),
                      hint: 'Waiting for the customer',
                      tint: summary.ready > 0 ? scheme.primary : null,
                    ),
                  ),
                  if (perms.canViewRevenue)
                    Expanded(
                      child: StatCard(
                        label: 'Outstanding',
                        value: CountUp(
                          value: summary.outstanding,
                          format: formatInr,
                        ),
                        hint: 'Unpaid on live orders',
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            Row(
              spacing: 12,
              children: [
                Expanded(
                  child: InlineSearch(
                    hint: 'Order no., name or phone',
                    onChanged: (v) => onFilter(filter.copyWith(query: v)),
                    suffix: _StatusFilterButton(
                      filter: filter,
                      summary: summary,
                      onFilter: onFilter,
                    ),
                  ),
                ),
                AddIconButton(
                  tooltip: 'New order',
                  onPressed: () => context.push('/orders/new'),
                ),
              ],
            ),
            const SizedBox(height: 16),
            shown.when(
              loading: () => const Padding(
                padding: EdgeInsets.symmetric(vertical: 48),
                child: Center(child: CircularProgressIndicator()),
              ),
              error: (e, _) => Center(child: Text('$e')),
              data: (list) => DataTableCard(
                cols: _cols,
                headers: const [
                  'Customer',
                  'Order',
                  'Promised',
                  'Status',
                  'Payment',
                  '',
                ],
                empty: all != null && all.isEmpty
                    ? 'No orders yet. Create the first one with “New order”.'
                    : 'No orders match',
                rows: [for (final i in list) _OrderRow(item: i, now: now)],
              ),
            ),
            const SizedBox(height: 12),
            if (all != null)
              shown.maybeWhen(
                data: (list) => Text(
                  'Showing ${list.length} of ${all.length} orders',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
                orElse: () => const SizedBox.shrink(),
              ),
          ],
        ),
      ),
    );
  }
}

/// The filter button inside the search box. It opens the status list (with
/// counts); an active filter shows as a pill that clears it when tapped.
class _StatusFilterButton extends StatelessWidget {
  const _StatusFilterButton({
    required this.filter,
    required this.summary,
    required this.onFilter,
  });

  final OrderFilter filter;
  final OrderSummary summary;
  final ValueChanged<OrderFilter> onFilter;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final label = filter.overdueOnly ? 'Overdue' : filter.status?.label;
    OrderFilter pick({OrderStatus? status, bool overdue = false}) =>
        filter.copyWith(status: () => status, overdueOnly: overdue);

    PopupMenuItem<OrderFilter> item(
      String text,
      int? count,
      OrderFilter value,
      bool on,
    ) => PopupMenuItem(
      value: value,
      child: Row(
        spacing: 10,
        children: [
          SizedBox(
            width: 20,
            child: on
                ? Icon(Icons.check_rounded, size: 18, color: scheme.primary)
                : null,
          ),
          Expanded(child: Text(text)),
          if (count != null)
            Text(
              '$count',
              style: TextStyle(
                color: scheme.onSurfaceVariant,
                fontFeatures: tabularFigures,
              ),
            ),
        ],
      ),
    );

    return Row(
      mainAxisSize: MainAxisSize.min,
      spacing: 4,
      children: [
        if (label != null)
          FilterPill(
            label: label,
            icon: Icons.close_rounded,
            selected: true,
            onChanged: (_) => onFilter(pick()),
          ),
        PopupMenuButton<OrderFilter>(
          tooltip: 'Filter by status',
          icon: Icon(
            Icons.filter_list_rounded,
            color: label != null ? scheme.primary : scheme.onSurfaceVariant,
          ),
          onSelected: onFilter,
          itemBuilder: (_) => [
            item('All', summary.total, pick(), label == null),
            for (final s in OrderStatus.values)
              item(
                s.label,
                summary.byStatus[s],
                pick(status: s),
                filter.status == s,
              ),
            item(
              'Overdue',
              summary.overdue,
              pick(overdue: true),
              filter.overdueOnly,
            ),
          ],
        ),
        const SizedBox(width: 4),
      ],
    );
  }
}

class _OrderRow extends StatelessWidget {
  const _OrderRow({required this.item, required this.now});
  final OrderListItem item;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final o = item.order;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final muted = theme.textTheme.bodySmall?.copyWith(
      color: scheme.onSurfaceVariant,
      fontFeatures: tabularFigures,
    );
    final overdue = OrderRules.isOverdue(o, now);
    final due = dueLabel(o, now);
    final pay = paymentLabel(o, item.paid);

    return TableRowLink(
      onTap: () => context.push('/orders/${o.id}'),
      semanticLabel:
          '${o.code}, ${item.customerName}, ${o.status.label}, ${pay.headline}',
      tint: overdue ? scheme.errorContainer.withValues(alpha: 0.4) : null,
      child: GridRow(
        cols: _cols,
        cells: [
          Row(
            spacing: 12,
            children: [
              StatusRingAvatar(
                name: item.customerName,
                status: o.status,
                size: 46,
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.customerName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleSmall?.copyWith(fontSize: 15),
                    ),
                    Text(item.customerPhone, style: muted),
                  ],
                ),
              ),
            ],
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                o.code,
                style: theme.textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                  fontFeatures: tabularFigures,
                ),
              ),
              Text(formatDayMonth(o.orderDate), style: muted),
            ],
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                due.main,
                style: theme.textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: due.late ? scheme.error : null,
                ),
              ),
              if (due.sub != null)
                Text(
                  due.sub!,
                  style: muted?.copyWith(color: due.late ? scheme.error : null),
                ),
            ],
          ),
          Align(alignment: Alignment.centerLeft, child: StatusChip(o.status)),
          _PaymentLedger(item: item),
          Icon(
            Icons.chevron_right_rounded,
            size: 18,
            color: scheme.onSurfaceVariant,
          ),
        ],
      ),
    );
  }
}

/// What is still owed, big, with a thin bar for how much of the bill is paid
/// and one muted line of detail. Settled and cancelled orders drop the bar.
class _PaymentLedger extends StatelessWidget {
  const _PaymentLedger({required this.item});
  final OrderListItem item;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final o = item.order;
    final pay = paymentLabel(o, item.paid);
    final cancelled = o.status == OrderStatus.cancelled;
    final settled = !cancelled && !pay.owing;
    final muted = theme.textTheme.bodySmall?.copyWith(
      color: scheme.onSurfaceVariant,
      fontFeatures: tabularFigures,
    );
    final color = cancelled
        ? scheme.onSurfaceVariant
        : settled
        ? context.oc.ready.fg
        : scheme.error;

    return Semantics(
      container: true,
      label:
          'Total ${formatInr(o.totalAmount)}, paid ${formatInr(item.paid)}, '
          '${cancelled
              ? 'cancelled'
              : settled
              ? 'settled'
              : 'balance ${formatInr(item.balance)}'}',
      child: ExcludeSemantics(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 190),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 5,
            children: [
              Text.rich(
                TextSpan(
                  children: [
                    TextSpan(
                      text: formatInr(
                        cancelled || settled ? o.totalAmount : item.balance,
                      ),
                      style: theme.textTheme.titleSmall?.copyWith(
                        color: color,
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        decoration: cancelled
                            ? TextDecoration.lineThrough
                            : null,
                      ),
                    ),
                    TextSpan(
                      text: cancelled
                          ? '  cancelled'
                          : settled
                          ? '  paid'
                          : '  due',
                      style: muted,
                    ),
                  ],
                ),
                style: const TextStyle(fontFeatures: tabularFigures),
              ),
              if (pay.owing) ...[
                PaidBar(fraction: pay.fraction, height: 4),
                Text(pay.detail, style: muted),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
