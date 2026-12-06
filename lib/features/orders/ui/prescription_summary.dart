import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/core.dart';
import '../../../core/ui/ui.dart';
import '../../auth/auth.dart';
import '../domain/order.dart';
import '../domain/order_rules.dart';
import '../domain/prescription.dart';
import 'order_providers.dart';

/// The prescription card on the order page: what was prescribed, with Add or
/// Edit while the order may still be changed.
class OrderPrescriptionCard extends ConsumerWidget {
  const OrderPrescriptionCard({super.key, required this.order});
  final Order order;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final role = ref.watch(currentRoleProvider);
    final rx = ref.watch(orderPrescriptionProvider(order.id));
    final canEdit = OrderRules.canEdit(order.status, role);
    final value = rx.value;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(16, 8, 8, 16),
      decoration: cardDecoration(context),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 8,
        children: [
          Row(
            children: [
              Expanded(
                child: Text('Prescription', style: theme.textTheme.titleMedium),
              ),
              if (canEdit)
                FilledButton.tonalIcon(
                  style: FilledButton.styleFrom(minimumSize: const Size(0, 42)),
                  icon: Icon(
                    value == null ? Icons.add_rounded : Icons.edit_outlined,
                  ),
                  label: Text(value == null ? 'Add prescription' : 'Edit'),
                  onPressed: () =>
                      context.push('/orders/${order.id}/prescription'),
                ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: value == null
                ? Padding(
                    padding: const EdgeInsets.only(top: 2, bottom: 4),
                    child: Text(
                      rx.isLoading ? '…' : 'No prescription recorded',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  )
                : PrescriptionSummary(value: value),
          ),
        ],
      ),
    );
  }
}

/// A prescription as a read-only table per eye, then PD, medicine and notes.
/// Rows nobody filled in are left out.
class PrescriptionSummary extends StatelessWidget {
  const PrescriptionSummary({super.key, required this.value});
  final Prescription value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final muted = scheme.onSurfaceVariant;
    final pd = [
      if (value.pdRight != null) 'R ${formatPd(value.pdRight!)}',
      if (value.pdLeft != null) 'L ${formatPd(value.pdLeft!)}',
      if (value.pdTotalShown != null) 'Total ${formatPd(value.pdTotalShown!)}',
    ];

    Widget fact(String label, String text) => Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 2,
      children: [
        Text(label, style: theme.textTheme.labelMedium?.copyWith(color: muted)),
        Text(text, style: theme.textTheme.bodyMedium),
      ],
    );

    return LayoutBuilder(
      builder: (context, box) {
        final eyes = [
          _EyeTable(title: 'Right eye', eye: value.right),
          _EyeTable(title: 'Left eye', eye: value.left),
        ];
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 14,
          children: [
            Text(
              'Prescribed on ${formatDate(value.date)}',
              style: theme.textTheme.bodySmall?.copyWith(color: muted),
            ),
            if (box.maxWidth >= 640)
              IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: 12,
                  children: [for (final e in eyes) Expanded(child: e)],
                ),
              )
            else
              Column(spacing: 12, children: eyes),
            if (pd.isNotEmpty) fact('PD (mm)', pd.join('   ')),
            if (value.medicine.isNotEmpty) fact('Medicine', value.medicine),
            if (value.notes.isNotEmpty) fact('Notes', value.notes),
          ],
        );
      },
    );
  }
}

class _EyeTable extends StatelessWidget {
  const _EyeTable({required this.title, required this.eye});
  final String title;
  final EyePrescription eye;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final muted = scheme.onSurfaceVariant;

    String? near(int? v) => v == null ? null : formatPower(v);
    final rows = <(String, List<String?>)>[
      (
        'D',
        [
          eye.text(RxField.sph),
          eye.text(RxField.cyl),
          eye.text(RxField.axis),
          eye.va,
        ],
      ),
      (
        'N',
        [
          near(eye.nearSph),
          near(eye.nearCyl),
          eye.nearAxis == null ? null : formatAxis(eye.nearAxis!),
          eye.nearVa,
        ],
      ),
      ('ADD', [eye.text(RxField.addition), null, null, null]),
      (
        'CL',
        [
          eye.text(RxField.clSph),
          eye.text(RxField.clCyl),
          eye.text(RxField.clAxis),
          eye.clVa,
        ],
      ),
    ].where((r) => r.$2.any((c) => c != null)).toList();

    Widget cell(String? t, {bool head = false}) => Expanded(
      child: Text(
        t ?? (head ? '' : '–'),
        textAlign: TextAlign.center,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: head
            ? theme.textTheme.labelSmall?.copyWith(
                color: muted,
                letterSpacing: 1,
                fontWeight: FontWeight.w700,
              )
            : theme.textTheme.bodyMedium?.copyWith(
                fontFeatures: tabularFigures,
                color: t == null ? muted : null,
                fontWeight: t == null ? null : FontWeight.w600,
              ),
      ),
    );

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: ShapeDecoration(
        color: scheme.surfaceContainerLow,
        shape: squircle(Radii.medium),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 8,
        children: [
          Text(title, style: theme.textTheme.titleSmall),
          if (rows.isEmpty)
            Text('Nothing recorded', style: TextStyle(color: muted))
          else ...[
            Row(
              children: [
                const SizedBox(width: 36),
                for (final h in const ['SPH', 'CYL', 'AXIS', 'VA'])
                  cell(h, head: true),
              ],
            ),
            for (final (label, cells) in rows)
              Row(
                children: [
                  SizedBox(
                    width: 36,
                    child: Text(
                      label,
                      style: theme.textTheme.labelLarge?.copyWith(
                        fontStyle: FontStyle.italic,
                        fontWeight: FontWeight.w800,
                        color: muted,
                      ),
                    ),
                  ),
                  for (final c in cells) cell(c),
                ],
              ),
          ],
        ],
      ),
    );
  }
}
