import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/core.dart';
import '../../../core/ui/ui.dart';
import '../../auth/auth.dart';
import '../domain/order.dart';
import '../domain/order_detail_view.dart';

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

/// Consultant and dates as tiles, two to a row.
class OrderFactTiles extends ConsumerWidget {
  const OrderFactTiles({super.key, required this.view, this.fill = true});
  final OrderDetailView view;

  /// Rows share the height given (wide page). Off, they are as tall as
  /// their content (phone).
  final bool fill;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final o = view.order;
    final scheme = Theme.of(context).colorScheme;
    final consultant = view.consultant;
    final canAdjust = ref.watch(permissionsProvider).canAdjustDeliveredAt;
    final due = view.due;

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
      final row = Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 12,
        children: [
          for (var j = 0; j < pair.length; j++)
            Expanded(
              flex: fill && pair.length == 2
                  ? ((i ~/ 2).isEven ? [3, 2][j] : [2, 3][j])
                  : 1,
              child: pair[j],
            ),
        ],
      );
      rows.add(fill ? Expanded(child: row) : IntrinsicHeight(child: row));
    }
    return Column(spacing: 12, children: rows);
  }
}
