import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/core.dart';
import '../../../core/ui/ui.dart';
import '../domain/order_detail_view.dart';
import 'status_chip.dart';
import 'status_visuals.dart';

class OrderHero extends StatelessWidget {
  const OrderHero({super.key, required this.view, this.wide = false});
  final OrderDetailView view;

  /// Wide page: the page header already shows the code and status, so the
  /// hero keeps just customer and money. The progress has its own tile.
  final bool wide;

  @override
  Widget build(BuildContext context) {
    final o = view.order;
    final theme = Theme.of(context);
    final oc = context.oc;
    final customer = view.customer;
    final cancelled = view.cancelled;
    final balance = view.balance;
    final settled = view.settled;
    final fraction = view.paidFraction;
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
                if (view.overdue) const OverdueBadge(),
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
                  _Fig('Paid', formatInr(view.paid), muted, oc.onHero),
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
