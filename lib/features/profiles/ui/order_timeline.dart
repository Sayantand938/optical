import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/core.dart';
import '../../../core/ui/ui.dart';
import '../../orders/orders.dart';

final _month = DateFormat(FormatConfig.monthYearPattern);

/// Every order of one person, newest first, on a vertical rail grouped by
/// month. Each entry shows status, the dates, and total / paid / balance, and
/// opens the order. [counterpart] names who is on the other side of the
/// order (the consultant on a customer's page, the customer on a
/// consultant's).
class OrderTimeline extends ConsumerStatefulWidget {
  const OrderTimeline({
    super.key,
    required this.items,
    required this.counterpart,
  });

  final List<OrderListItem> items;
  final String? Function(OrderListItem item) counterpart;

  @override
  ConsumerState<OrderTimeline> createState() => _OrderTimelineState();
}

class _OrderTimelineState extends ConsumerState<OrderTimeline> {
  int _shown = Sizes.tablePageRows;

  @override
  Widget build(BuildContext context) {
    final all = widget.items;
    final items = all.length <= _shown ? all : all.sublist(0, _shown);
    final hidden = all.length - items.length;
    final now = ref.watch(todayProvider);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (var i = 0; i < items.length; i++) ...[
          if (i == 0 || !_sameMonth(items[i - 1], items[i]))
            _MonthLabel(_month.format(items[i].order.orderDate), first: i == 0),
          FadeSlideIn(
            index: i,
            offset: 8,
            child: _Entry(
              item: items[i],
              now: now,
              counterpart: widget.counterpart(items[i]),
              last: i == items.length - 1 && hidden == 0,
              lastInMonth:
                  i == items.length - 1 || !_sameMonth(items[i], items[i + 1]),
            ),
          ),
        ],
        if (hidden > 0)
          Padding(
            padding: const EdgeInsets.only(left: 30, top: 4),
            child: TextButton(
              onPressed: () => setState(() => _shown += Sizes.tablePageRows),
              child: Text(
                'Show ${hidden < Sizes.tablePageRows ? hidden : Sizes.tablePageRows} more '
                '($hidden left)',
              ),
            ),
          ),
      ],
    );
  }

  bool _sameMonth(OrderListItem a, OrderListItem b) =>
      a.order.orderDate.year == b.order.orderDate.year &&
      a.order.orderDate.month == b.order.orderDate.month;
}

class _MonthLabel extends StatelessWidget {
  const _MonthLabel(this.text, {required this.first});
  final String text;
  final bool first;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: EdgeInsets.only(top: first ? 0 : 6, bottom: 8, left: 30),
      child: Text(
        text.toUpperCase(),
        style: theme.textTheme.labelSmall?.copyWith(
          color: theme.colorScheme.onSurfaceVariant,
          letterSpacing: 0.9,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class _Entry extends StatelessWidget {
  const _Entry({
    required this.item,
    required this.now,
    required this.counterpart,
    required this.last,
    required this.lastInMonth,
  });

  final OrderListItem item;
  final DateTime now;
  final String? counterpart;

  /// The final entry: the rail stops at its dot.
  final bool last;
  final bool lastInMonth;

  @override
  Widget build(BuildContext context) {
    final o = item.order;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final tone = context.oc.tone(o.status);
    final cancelled = o.status == OrderStatus.cancelled;
    final due = dueLabel(o, now);
    final pay = paymentLabel(o, item.paid);
    final muted = theme.textTheme.bodySmall?.copyWith(
      color: scheme.onSurfaceVariant,
      fontFeatures: tabularFigures,
    );
    final settled = !cancelled && !pay.owing;
    final amountColor = cancelled
        ? scheme.onSurfaceVariant
        : pay.owing
        ? scheme.error
        : null;

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 12,
        children: [
          SizedBox(
            width: 18,
            child: Column(
              children: [
                const SizedBox(height: 20),
                Container(
                  width: 12,
                  height: 12,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: tone.fg,
                    border: Border.all(color: scheme.surface, width: 2),
                  ),
                ),
                if (!last)
                  Expanded(
                    child: Container(width: 2, color: scheme.outlineVariant),
                  ),
              ],
            ),
          ),
          Expanded(
            child: Padding(
              padding: EdgeInsets.zero,
              child: Pressable(
                radius: Radii.medium,
                semanticLabel: '${o.code}, ${o.status.label}, ${pay.headline}',
                onTap: () => context.push('/orders/${o.id}'),
                // No card: just a line of text, a hairline between orders.
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 4,
                    vertical: 14,
                  ),
                  decoration: BoxDecoration(
                    border: last
                        ? null
                        : Border(
                            bottom: BorderSide(color: scheme.outlineVariant),
                          ),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    spacing: 16,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          spacing: 3,
                          children: [
                            Wrap(
                              spacing: 10,
                              crossAxisAlignment: WrapCrossAlignment.center,
                              children: [
                                Text(
                                  o.code,
                                  style: theme.textTheme.titleSmall?.copyWith(
                                    fontFeatures: tabularFigures,
                                  ),
                                ),
                                Text(
                                  o.status.label,
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    color: tone.fg,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ],
                            ),
                            Text.rich(
                              TextSpan(
                                children: [
                                  TextSpan(
                                    text: [
                                      formatDate(o.orderDate),
                                      ?counterpart,
                                    ].join('  ·  '),
                                  ),
                                  if (due.late)
                                    TextSpan(
                                      text: '  ·  ${due.sub}',
                                      style: TextStyle(color: scheme.error),
                                    ),
                                ],
                              ),
                              style: muted,
                            ),
                          ],
                        ),
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        spacing: 3,
                        children: [
                          Text(
                            formatInr(
                              cancelled || settled
                                  ? o.totalAmount
                                  : item.balance,
                            ),
                            style: theme.textTheme.titleMedium?.copyWith(
                              color: amountColor,
                              fontFeatures: tabularFigures,
                              decoration: cancelled
                                  ? TextDecoration.lineThrough
                                  : null,
                            ),
                          ),
                          Text(
                            cancelled
                                ? 'cancelled'
                                : settled
                                ? 'paid in full'
                                : 'balance due',
                            style: muted,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
