import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/core.dart';
import '../../../core/ui/ui.dart';
import '../../auth/auth.dart';
import '../domain/order.dart';
import '../domain/order_rules.dart';
import '../domain/order_summary.dart';
import 'order_providers.dart';
import 'status_chip.dart';
import 'orders_wide.dart';
import 'status_visuals.dart';

class OrdersPage extends ConsumerStatefulWidget {
  const OrdersPage({super.key});

  @override
  ConsumerState<OrdersPage> createState() => _OrdersPageState();
}

class _OrdersPageState extends ConsumerState<OrdersPage> {
  OrderFilter _filter = const OrderFilter();

  @override
  Widget build(BuildContext context) {
    if (isWideLayout(context)) {
      return WideOrdersView(
        filter: _filter,
        onFilter: (f) => setState(() => _filter = f),
      );
    }
    final orders = ref.watch(orderListProvider(_filter));
    final filtered =
        _filter.query.isNotEmpty ||
        _filter.status != null ||
        _filter.overdueOnly;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Orders'),
        actions: const [AccountMenuButton()],
      ),
      floatingActionButton: FloatingActionButton(
        tooltip: 'New order',
        onPressed: () => context.push('/orders/new'),
        child: const Icon(Icons.add_rounded),
      ),
      body: ContentWidth(
        child: Column(
          children: [
            SearchField(
              hint: 'Search by order number, name or phone',
              onChanged: (v) =>
                  setState(() => _filter = _filter.copyWith(query: v)),
            ),
            SizedBox(
              height: 46,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                children: [
                  for (final s in OrderStatus.values)
                    Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: FilterPill(
                        label: s.label,
                        selected: _filter.status == s,
                        onChanged: (on) => setState(
                          () => _filter = _filter.copyWith(
                            status: () => on ? s : null,
                          ),
                        ),
                      ),
                    ),
                  FilterPill(
                    label: 'Overdue',
                    icon: Icons.schedule_rounded,
                    selected: _filter.overdueOnly,
                    onChanged: (on) => setState(
                      () => _filter = _filter.copyWith(overdueOnly: on),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 6),
            Expanded(
              child: orders.when(
                loading: () => const _SkeletonList(),
                error: (e, _) => Center(child: Text('$e')),
                data: (list) => list.isEmpty
                    ? EmptyState(
                        icon: Icons.receipt_long_outlined,
                        message: filtered ? 'No orders match' : 'No orders yet',
                        actionLabel: filtered ? null : 'Create the first order',
                        onAction: filtered
                            ? null
                            : () => context.push('/orders/new'),
                      )
                    : ListView.builder(
                        padding: EdgeInsets.only(
                          bottom: listBottomInset(context),
                        ),
                        // The summary is the first row; it scrolls away and is
                        // hidden while a search or filter is on.
                        itemCount: list.length + (filtered ? 0 : 1),
                        itemBuilder: (context, i) {
                          if (!filtered && i == 0) return const _Glance();
                          final n = filtered ? i : i - 1;
                          return _OrderTile(item: list[n], index: i);
                        },
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Greeting and the numbers worth a glance, over every order.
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
    final now = DateTime.now();

    final summary = OrderSummary.of(all, now);
    final open = summary.open, ready = summary.ready, overdue = summary.overdue;
    final due = summary.outstanding;

    final hour = now.hour;
    final greeting = hour < 12
        ? 'Good morning'
        : hour < 17
        ? 'Good afternoon'
        : 'Good evening';
    final first = user.displayName.trim().split(' ').first;

    Widget stat(String label, int value, {Color? tint}) => Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 2,
        children: [
          CountUp(
            value: value,
            format: (v) => '$v',
            style: theme.textTheme.headlineMedium?.copyWith(
              color: tint ?? oc.onHero,
            ),
          ),
          Text(
            label,
            style: theme.textTheme.labelMedium?.copyWith(
              color: oc.onHero.withValues(alpha: 0.65),
            ),
          ),
        ],
      ),
    );

    return FadeSlideIn(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 10),
        child: HeroPanel(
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
                          style: theme.textTheme.titleLarge?.copyWith(
                            color: oc.onHero,
                          ),
                        ),
                      ],
                    ),
                  ),
                  LensMark(width: 46, color: oc.onHero, glint: oc.glint),
                ],
              ),
              Row(
                children: [
                  stat('Open orders', open),
                  stat('Ready', ready),
                  stat(
                    'Overdue',
                    overdue,
                    tint: overdue > 0 ? oc.warnOnHero : null,
                  ),
                ],
              ),
              if (perms.canViewRevenue)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 12,
                  ),
                  decoration: ShapeDecoration(
                    color: Colors.white.withValues(alpha: 0.1),
                    shape: squircle(Radii.medium),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Balance due across orders',
                          style: theme.textTheme.labelMedium?.copyWith(
                            color: oc.onHero.withValues(alpha: 0.75),
                          ),
                        ),
                      ),
                      CountUp(
                        value: due,
                        format: formatInr,
                        style: theme.textTheme.titleMedium?.copyWith(
                          color: oc.glint,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _OrderTile extends StatelessWidget {
  const _OrderTile({required this.item, required this.index});
  final OrderListItem item;
  final int index;

  @override
  Widget build(BuildContext context) {
    final o = item.order;
    final overdue = OrderRules.isOverdue(o, DateTime.now());
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final cancelled = o.status == OrderStatus.cancelled;
    final settled = !cancelled && item.balance <= 0;
    final amountColor = cancelled
        ? scheme.onSurfaceVariant
        : settled
        ? context.oc.ready.fg
        : scheme.onSurface;
    final caption = cancelled
        ? 'Cancelled'
        : settled
        ? 'Paid in full'
        : 'Balance due';
    final amount = cancelled
        ? formatInr(o.totalAmount)
        : settled
        ? formatInr(o.totalAmount)
        : formatInr(item.balance);

    return FadeSlideIn(
      index: index,
      child: Padding(
        padding: listCardMargin,
        child: Pressable(
          onTap: () => context.push('/orders/${o.id}'),
          semanticLabel:
              '${o.code}, ${item.customerName}, ${o.status.label}, '
              '$caption $amount',
          child: Container(
            padding: const EdgeInsets.all(14),
            decoration: cardDecoration(
              context,
              color: overdue
                  ? Color.alphaBlend(
                      scheme.errorContainer.withValues(alpha: 0.45),
                      scheme.surfaceContainerLowest,
                    )
                  : null,
            ),
            child: Row(
              spacing: 14,
              children: [
                StatusRingAvatar(name: item.customerName, status: o.status),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: 6,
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
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                          fontFeatures: tabularFigures,
                        ),
                      ),
                      Wrap(
                        spacing: 6,
                        runSpacing: 4,
                        children: [
                          StatusChip(o.status),
                          if (overdue) const OverdueBadge(),
                        ],
                      ),
                    ],
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  spacing: 2,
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
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SkeletonList extends StatelessWidget {
  const _SkeletonList();

  @override
  Widget build(BuildContext context) => ListView.builder(
    physics: const NeverScrollableScrollPhysics(),
    itemCount: 6,
    itemBuilder: (context, _) => Padding(
      padding: listCardMargin,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: cardDecoration(context),
        child: const Row(
          spacing: 14,
          children: [
            Skeleton(width: 56, height: 56, radius: 28),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 8,
                children: [
                  Skeleton(width: 140, height: 14),
                  Skeleton(width: 100, height: 11),
                  Skeleton(width: 70, height: 20, radius: 10),
                ],
              ),
            ),
            Skeleton(width: 64, height: 18),
          ],
        ),
      ),
    ),
  );
}
