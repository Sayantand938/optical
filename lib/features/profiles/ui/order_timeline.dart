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
class OrderTimeline extends StatefulWidget {
  const OrderTimeline({
    super.key,
    required this.items,
    required this.counterpart,
  });

  final List<OrderListItem> items;
  final String? Function(OrderListItem item) counterpart;

  @override
  State<OrderTimeline> createState() => _OrderTimelineState();
}

class _OrderTimelineState extends State<OrderTimeline> {
  int _shown = Sizes.tablePageRows;

  @override
  Widget build(BuildContext context) {
    final all = widget.items;
    final items = all.length <= _shown ? all : all.sublist(0, _shown);
    final hidden = all.length - items.length;
    final now = DateTime.now();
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
    final balanceColor = cancelled
        ? scheme.onSurfaceVariant
        : pay.owing
        ? scheme.error
        : context.oc.ready.fg;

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
              padding: const EdgeInsets.only(bottom: 10),
              child: Pressable(
                radius: Radii.medium,
                semanticLabel: '${o.code}, ${o.status.label}, ${pay.headline}',
                onTap: () => context.push('/orders/${o.id}'),
                child: Container(
                  padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
                  decoration: cardDecoration(
                    context,
                    color: scheme.surfaceContainerLowest,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: 8,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        spacing: 10,
                        children: [
                          // Wraps the chip under the code on a narrow phone.
                          Expanded(
                            child: Wrap(
                              spacing: 10,
                              runSpacing: 6,
                              crossAxisAlignment: WrapCrossAlignment.center,
                              children: [
                                Text(
                                  o.code,
                                  style: theme.textTheme.titleSmall?.copyWith(
                                    fontFeatures: tabularFigures,
                                  ),
                                ),
                                StatusChip(o.status),
                              ],
                            ),
                          ),
                          Text(formatDate(o.orderDate), style: muted),
                        ],
                      ),
                      Wrap(
                        spacing: 14,
                        runSpacing: 2,
                        children: [
                          if (counterpart != null)
                            Text(counterpart!, style: muted),
                          if (!cancelled)
                            Text('Promised ${due.main}', style: muted),
                          if (due.sub != null)
                            Text(
                              due.sub!,
                              style: muted?.copyWith(
                                color: due.late ? scheme.error : null,
                              ),
                            ),
                        ],
                      ),
                      Wrap(
                        spacing: 18,
                        runSpacing: 2,
                        children: [
                          _Amount('Total', formatInr(o.totalAmount)),
                          _Amount('Paid', formatInr(item.paid)),
                          _Amount(
                            'Balance',
                            cancelled
                                ? '—'
                                : pay.owing
                                ? formatInr(item.balance)
                                : 'Settled',
                            color: balanceColor,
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

class _Amount extends StatelessWidget {
  const _Amount(this.label, this.value, {this.color});
  final String label;
  final String value;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Text.rich(
      TextSpan(
        children: [
          TextSpan(
            text: '$label  ',
            style: TextStyle(color: theme.colorScheme.onSurfaceVariant),
          ),
          TextSpan(
            text: value,
            style: TextStyle(color: color, fontWeight: FontWeight.w700),
          ),
        ],
      ),
      style: theme.textTheme.bodySmall?.copyWith(fontFeatures: tabularFigures),
    );
  }
}
