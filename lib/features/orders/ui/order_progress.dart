import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/core.dart';
import '../../../core/ui/ui.dart';
import '../../auth/auth.dart';
import '../domain/order_detail_view.dart';
import '../domain/order_rules.dart';

class StatusActions extends ConsumerWidget {
  const StatusActions({super.key, required this.view});
  final OrderDetailView view;

  Future<void> _move(
    BuildContext context,
    WidgetRef ref,
    OrderStatus to,
  ) async {
    final o = view.order;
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
    } else if (to == OrderStatus.delivered && view.balance > 0) {
      final ok = await confirm(
        context,
        title: 'Balance pending',
        message:
            '${formatInr(view.balance)} is still unpaid. Mark as Delivered anyway?',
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
    final status = view.order.status;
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
}

/// Where the order stands: the tick list and the three buttons. One slim row
/// when there is room; on a phone the list is two to a row with the buttons
/// underneath.
class OrderProgressCard extends StatelessWidget {
  const OrderProgressCard({super.key, required this.view, this.narrow = false});
  final OrderDetailView view;
  final bool narrow;

  @override
  Widget build(BuildContext context) {
    final status = view.order.status;
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(horizontal: narrow ? 18 : 24, vertical: 16),
      decoration: cardDecoration(context),
      child: narrow
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 14,
              children: [
                StatusChecklist(status: status, columns: 2),
                Align(
                  alignment: Alignment.centerRight,
                  child: StatusActions(view: view),
                ),
              ],
            )
          : Row(
              spacing: 32,
              children: [
                Expanded(child: StatusChecklist(status: status)),
                StatusActions(view: view),
              ],
            ),
    );
  }
}

/// The steps of an order as a to-do list: ticked when done, ringed when
/// current, empty when still to come. A cancelled order has none ticked.
class StatusChecklist extends StatelessWidget {
  const StatusChecklist({super.key, required this.status, this.columns = 4});
  final OrderStatus status;

  /// Steps per row.
  final int columns;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    const chain = OrderRules.chain;
    final cancelled = status == OrderStatus.cancelled;
    final current = chain.indexOf(status);
    // Delivered is the last step: once reached, everything is done.
    final finished = status == OrderStatus.delivered;
    Widget step(int i) => Row(
      spacing: 10,
      children: [
        StepMark(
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
    );
    return Column(
      spacing: 12,
      children: [
        for (var r = 0; r < chain.length; r += columns)
          Row(
            children: [
              for (var i = r; i < r + columns; i++)
                Expanded(
                  child: i < chain.length ? step(i) : const SizedBox.shrink(),
                ),
            ],
          ),
      ],
    );
  }
}

class StepMark extends StatelessWidget {
  const StepMark({super.key, required this.done, required this.current});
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
