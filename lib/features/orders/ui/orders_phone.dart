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
import 'status_visuals.dart';

/// The orders list on a phone: a summary bento (greeting and money in a hero,
/// then count tiles) followed by plain rows with hairlines between them.
/// The summary is the first row; it scrolls away and is hidden while a search
/// or filter is on ([filtered]).
class PhoneOrderList extends StatelessWidget {
  const PhoneOrderList({
    super.key,
    required this.items,
    required this.filtered,
  });

  final List<OrderListItem> items;
  final bool filtered;

  @override
  Widget build(BuildContext context) => ListView.builder(
    padding: EdgeInsets.only(bottom: listBottomInset(context)),
    itemCount: items.length + (filtered ? 0 : 1),
    itemBuilder: (context, i) {
      if (!filtered && i == 0) return const _Glance();
      final n = filtered ? i : i - 1;
      return _OrderRow(item: items[n], index: i, last: n == items.length - 1);
    },
  );
}

/// Placeholder rows while the list loads.
class PhoneOrderSkeleton extends StatelessWidget {
  const PhoneOrderSkeleton({super.key});

  @override
  Widget build(BuildContext context) => ListView.builder(
    physics: const NeverScrollableScrollPhysics(),
    itemCount: 6,
    itemBuilder: (context, _) => const Padding(
      padding: EdgeInsets.symmetric(horizontal: 28, vertical: 14),
      child: Row(
        spacing: 14,
        children: [
          Skeleton(width: 52, height: 52, radius: 26),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 8,
              children: [
                Skeleton(width: 140, height: 14),
                Skeleton(width: 100, height: 11),
                Skeleton(width: 70, height: 11),
              ],
            ),
          ),
          Skeleton(width: 64, height: 18),
        ],
      ),
    ),
  );
}

/// Greeting and money in a hero, then the counts worth a glance as tiles,
/// over every order.
class _Glance extends ConsumerWidget {
  const _Glance();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final all = ref.watch(orderListProvider(const OrderFilter())).value;
    if (all == null) return const SizedBox.shrink();
    final user = ref.watch(currentUserProvider);
    final perms = ref.watch(permissionsProvider);
    final oc = context.oc;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final now = ref.watch(todayProvider);
    final summary = OrderSummary.of(all, now);
    final muted = oc.onHero.withValues(alpha: 0.68);

    final hour = now.hour;
    final greeting = hour < 12
        ? 'Good morning'
        : hour < 17
        ? 'Good afternoon'
        : 'Good evening';
    final first = user.displayName.trim().split(' ').first;

    Widget count(int value) => CountUp(value: value, format: (v) => '$v');

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
      child: Column(
        spacing: 12,
        children: [
          FadeSlideIn(
            child: HeroPanel(
              padding: const EdgeInsets.fromLTRB(22, 20, 22, 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 18,
                children: [
                  Row(
                    spacing: 12,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          spacing: 2,
                          children: [
                            Text(
                              formatDate(now),
                              style: theme.textTheme.labelMedium?.copyWith(
                                color: oc.glint,
                                letterSpacing: 0.4,
                              ),
                            ),
                            Text(
                              '$greeting, $first',
                              style: theme.textTheme.headlineSmall?.copyWith(
                                color: oc.onHero,
                              ),
                            ),
                            Text(
                              '${summary.total} orders · newest first',
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: muted,
                              ),
                            ),
                          ],
                        ),
                      ),
                      LensMark(width: 46, color: oc.onHero),
                    ],
                  ),
                  if (perms.canViewRevenue)
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Balance due across orders',
                          style: theme.textTheme.labelMedium?.copyWith(
                            color: muted,
                          ),
                        ),
                        CountUp(
                          value: summary.outstanding,
                          format: formatInr,
                          style: theme.textTheme.headlineLarge?.copyWith(
                            fontSize: 40,
                            letterSpacing: -1.6,
                            color: oc.onHero,
                          ),
                        ),
                      ],
                    ),
                ],
              ),
            ),
          ),
          FadeSlideIn(
            index: 1,
            child: IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 12,
                children: [
                  Expanded(
                    child: StatCard(label: 'Open', value: count(summary.open)),
                  ),
                  Expanded(
                    child: StatCard(
                      label: 'Ready',
                      value: count(summary.ready),
                      tint: summary.ready > 0 ? scheme.primary : null,
                    ),
                  ),
                  Expanded(
                    child: StatCard(
                      label: 'Overdue',
                      value: count(summary.overdue),
                      tint: summary.overdue > 0 ? scheme.error : null,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// One order: no card, just a line of text and a hairline under it. A status
/// ring for the customer, the dates, the status, and what is still owed.
/// Overdue orders sit on a soft red tint.
class _OrderRow extends ConsumerWidget {
  const _OrderRow({
    required this.item,
    required this.index,
    required this.last,
  });
  final OrderListItem item;
  final int index;
  final bool last;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final o = item.order;
    final now = ref.watch(todayProvider);
    final overdue = OrderRules.isOverdue(o, now);
    final due = dueLabel(o, now);
    final pay = paymentLabel(o, item.paid);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final tone = context.oc.tone(o.status);
    final cancelled = o.status == OrderStatus.cancelled;
    final amountColor = cancelled
        ? scheme.onSurfaceVariant
        : pay.settled
        ? context.oc.ready.fg
        : scheme.onSurface;
    final caption = cancelled
        ? 'Cancelled'
        : pay.settled
        ? 'Paid in full'
        : 'Balance due';
    final amount = formatInr(pay.owing ? item.balance : o.totalAmount);
    final muted = theme.textTheme.bodySmall?.copyWith(
      color: scheme.onSurfaceVariant,
      fontFeatures: tabularFigures,
    );

    return FadeSlideIn(
      index: index,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Column(
          children: [
            Pressable(
              radius: Radii.medium,
              onTap: () => context.push('/orders/${o.id}'),
              semanticLabel:
                  '${o.code}, ${item.customerName}, ${o.status.label}'
                  '${overdue ? ', overdue' : ''}, $caption $amount',
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 14,
                ),
                decoration: overdue
                    ? ShapeDecoration(
                        color: Color.alphaBlend(
                          scheme.errorContainer.withValues(alpha: 0.45),
                          scheme.surface,
                        ),
                        shape: squircle(Radii.medium),
                      )
                    : null,
                child: Row(
                  spacing: 14,
                  children: [
                    StatusRingAvatar(
                      name: item.customerName,
                      status: o.status,
                      size: 52,
                    ),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        spacing: 3,
                        children: [
                          Text(
                            item.customerName,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.titleSmall?.copyWith(
                              fontSize: 15.5,
                            ),
                          ),
                          Text(
                            [
                              o.code,
                              if (o.promisedDate != null)
                                'Due ${formatDayMonth(o.promisedDate!)}',
                            ].join('  ·  '),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: muted,
                          ),
                          Text.rich(
                            TextSpan(
                              children: [
                                TextSpan(
                                  text: o.status.label,
                                  style: TextStyle(
                                    color: tone.fg,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                if (due.late)
                                  TextSpan(
                                    text: '  ·  ${due.sub}',
                                    style: TextStyle(
                                      color: scheme.error,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                              ],
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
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
                          amount,
                          style: theme.textTheme.titleMedium?.copyWith(
                            color: amountColor,
                            fontWeight: FontWeight.w800,
                            fontFeatures: tabularFigures,
                            decoration: cancelled
                                ? TextDecoration.lineThrough
                                : null,
                          ),
                        ),
                        Text(
                          caption,
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                        if (pay.owing)
                          SizedBox(
                            width: 64,
                            child: PaidBar(fraction: pay.fraction, height: 4),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            if (!last)
              Container(
                height: 1,
                margin: const EdgeInsets.symmetric(horizontal: 12),
                color: scheme.outlineVariant,
              ),
          ],
        ),
      ),
    );
  }
}
