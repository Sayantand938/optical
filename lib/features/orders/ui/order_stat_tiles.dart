import 'package:material_ui/material_ui.dart';

import '../../../core/core.dart';
import '../../../core/ui/ui.dart';
import '../domain/order_summary.dart';

/// The Open, Ready and Overdue tiles above the orders list. The wide page
/// shows them with a hint line; phones use [compact] short labels. Ready and
/// Overdue tint only while there is something to act on.
class OpenOrdersTile extends StatelessWidget {
  const OpenOrdersTile(this.summary, {super.key, this.compact = false});
  final OrderSummary summary;
  final bool compact;

  @override
  Widget build(BuildContext context) => StatCard(
    label: compact ? 'Open' : 'Open orders',
    value: _count(summary.open),
    hint: compact ? null : 'Not yet delivered',
  );
}

class ReadyOrdersTile extends StatelessWidget {
  const ReadyOrdersTile(this.summary, {super.key, this.compact = false});
  final OrderSummary summary;
  final bool compact;

  @override
  Widget build(BuildContext context) => StatCard(
    label: compact ? 'Ready' : 'Ready to collect',
    value: _count(summary.ready),
    hint: compact ? null : 'Waiting for the customer',
    tint: summary.ready > 0 ? Theme.of(context).colorScheme.primary : null,
  );
}

class OverdueOrdersTile extends StatelessWidget {
  const OverdueOrdersTile(this.summary, {super.key, this.compact = false});
  final OrderSummary summary;
  final bool compact;

  @override
  Widget build(BuildContext context) => StatCard(
    label: 'Overdue',
    value: _count(summary.overdue),
    hint: compact ? null : 'Past promised date',
    tint: summary.overdue > 0 ? Theme.of(context).colorScheme.error : null,
  );
}

class OutstandingTile extends StatelessWidget {
  const OutstandingTile(this.summary, {super.key});
  final OrderSummary summary;

  @override
  Widget build(BuildContext context) => StatCard(
    label: 'Outstanding',
    value: CountUp(value: summary.outstanding, format: formatInr),
    hint: 'Unpaid on live orders',
  );
}

Widget _count(int value) => CountUp(value: value, format: (v) => '$v');
