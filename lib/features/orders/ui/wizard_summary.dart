import 'package:material_ui/material_ui.dart';

import '../../../core/core.dart';
import '../../../core/ui/ui.dart';
import '../../consultants/consultants.dart';
import '../../customers/customers.dart';
import '../domain/order.dart';
import 'status_visuals.dart';

/// Everything the wizard has collected so far. The summary beside it and the
/// review step both draw from this.
class WizardDraft {
  const WizardDraft({
    required this.customer,
    required this.consultant,
    required this.orderDate,
    required this.promisedDate,
    required this.status,
    required this.orderNumber,
    required this.total,
    required this.paid,
    required this.method,
    required this.paymentDate,
    this.hasPrescription = false,
    this.prescriptionBrief,
  });

  final Customer? customer;
  final Consultant? consultant;
  final DateTime orderDate;
  final DateTime? promisedDate;
  final OrderStatus status;

  /// The shop order id typed, or null while blank or not a number.
  final int? orderNumber;

  /// Paise; 0 until a valid total is typed.
  final int total;
  final int paid;
  final PaymentMethod method;
  final DateTime paymentDate;

  /// Whether the Prescription step has anything in it, and a one-line look
  /// at it (the distance spheres) if it has.
  final bool hasPrescription;
  final String? prescriptionBrief;

  int get balance => total - paid;
}

/// The order so far, on a dark panel beside the wizard (wide windows).
class WizardSummaryPanel extends StatelessWidget {
  const WizardSummaryPanel({super.key, required this.draft});
  final WizardDraft draft;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final oc = context.oc;
    final muted = oc.onHero.withValues(alpha: 0.65);
    final customer = draft.customer;

    Widget row(IconData icon, String label, String? value) => Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 12,
      children: [
        Icon(icon, size: 18, color: oc.glint),
        Expanded(
          child: Text(label, style: TextStyle(color: muted)),
        ),
        Flexible(
          child: Text(
            value ?? '—',
            textAlign: TextAlign.end,
            style: TextStyle(
              color: value == null ? muted : oc.onHero,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );

    return HeroPanel(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 16,
        children: [
          Text(
            'ORDER SO FAR',
            style: theme.textTheme.labelMedium?.copyWith(
              color: oc.glint,
              letterSpacing: 1.4,
              fontWeight: FontWeight.w800,
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 2,
            children: [
              Text(
                customer?.displayName ?? 'No customer yet',
                style: theme.textTheme.titleLarge?.copyWith(
                  color: customer == null ? muted : oc.onHero,
                  fontWeight: FontWeight.w700,
                ),
              ),
              Text(
                customer?.phone1 ?? 'Pick one in step 1',
                style: theme.textTheme.bodySmall?.copyWith(color: muted),
              ),
            ],
          ),
          Divider(height: 1, color: oc.onHero.withValues(alpha: 0.2)),
          row(
            Icons.medical_services_outlined,
            'Consultant',
            draft.consultant?.displayName,
          ),
          row(
            Icons.tag,
            'Order ID',
            draft.orderNumber == null
                ? null
                : formatOrderNumber(draft.orderNumber!),
          ),
          row(Icons.event_outlined, 'Order date', formatDate(draft.orderDate)),
          row(
            Icons.event_available_outlined,
            'Promised',
            draft.promisedDate == null ? null : formatDate(draft.promisedDate!),
          ),
          row(Icons.flag_outlined, 'Status', draft.status.label),
          row(
            Icons.remove_red_eye_outlined,
            'Prescription',
            draft.hasPrescription ? 'Added' : null,
          ),
          Divider(height: 1, color: oc.onHero.withValues(alpha: 0.2)),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 8,
            children: [
              Text(
                draft.total == 0 ? 'Total' : 'Balance',
                style: theme.textTheme.labelMedium?.copyWith(color: muted),
              ),
              Text(
                draft.total == 0 ? '—' : formatInr(draft.balance),
                style: theme.textTheme.headlineMedium?.copyWith(
                  color: oc.onHero,
                  fontWeight: FontWeight.w800,
                  fontFeatures: tabularFigures,
                ),
              ),
              if (draft.total > 0) ...[
                PaidBar(
                  fraction: draft.paid / draft.total,
                  onDark: true,
                  height: 8,
                ),
                Text(
                  '${formatInr(draft.paid)} paid of ${formatInr(draft.total)}',
                  style: theme.textTheme.bodySmall?.copyWith(color: muted),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

/// The last step: the same bento as the finished order, to check before
/// saving.
class WizardReview extends StatelessWidget {
  const WizardReview({super.key, required this.draft, required this.wide});
  final WizardDraft draft;
  final bool wide;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final oc = context.oc;
    final muted = oc.onHero.withValues(alpha: 0.68);
    final customer = draft.customer!;
    final settled = draft.balance <= 0;

    Widget fig(String label, String value, {bool end = false}) => Column(
      crossAxisAlignment: end
          ? CrossAxisAlignment.end
          : CrossAxisAlignment.start,
      children: [
        Text(label, style: theme.textTheme.labelSmall?.copyWith(color: muted)),
        Text(
          value,
          style: theme.textTheme.titleSmall?.copyWith(
            color: oc.onHero,
            fontFeatures: tabularFigures,
          ),
        ),
      ],
    );

    final hero = HeroPanel(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 18,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 2,
            children: [
              Text(
                'CUSTOMER',
                style: theme.textTheme.labelMedium?.copyWith(
                  color: oc.glint,
                  letterSpacing: 1.4,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                customer.displayName,
                style: theme.textTheme.headlineSmall?.copyWith(
                  color: oc.onHero,
                ),
              ),
              Text(
                customer.phone1,
                style: theme.textTheme.bodySmall?.copyWith(color: muted),
              ),
              if (draft.orderNumber != null)
                Text(
                  'Order ${formatOrderNumber(draft.orderNumber!)}',
                  style: theme.textTheme.bodySmall?.copyWith(color: muted),
                ),
            ],
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Total',
                style: theme.textTheme.labelMedium?.copyWith(color: muted),
              ),
              Text(
                formatInr(draft.total),
                style: theme.textTheme.headlineLarge?.copyWith(
                  fontSize: 44,
                  letterSpacing: -1.8,
                  color: oc.onHero,
                ),
              ),
            ],
          ),
          Column(
            spacing: 8,
            children: [
              PaidBar(
                fraction: draft.total == 0 ? 0 : draft.paid / draft.total,
                onDark: true,
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  fig('Paid now', formatInr(draft.paid)),
                  fig(
                    settled ? 'Settled' : 'Balance',
                    formatInr(draft.balance),
                    end: true,
                  ),
                ],
              ),
            ],
          ),
          if (draft.paid > 0)
            Text(
              'Paid by ${draft.method.label} on ${formatDate(draft.paymentDate)}',
              style: theme.textTheme.bodySmall?.copyWith(color: muted),
            ),
        ],
      ),
    );

    final tone = oc.tone(draft.status);
    final tiles = <Widget>[
      StatCard(
        label: 'Consultant',
        icon: Icons.medical_services_outlined,
        value: _tileText(
          draft.consultant?.displayName ?? 'None',
          dim: draft.consultant == null,
          scheme: scheme,
        ),
        hint: draft.consultant?.role.label,
      ),
      StatCard(
        label: 'Status',
        icon: Icons.flag_outlined,
        tint: tone.fg,
        value: _tileText(draft.status.label, scheme: scheme),
      ),
      StatCard(
        label: 'Order date',
        icon: Icons.event_outlined,
        value: _tileText(formatDate(draft.orderDate), scheme: scheme),
      ),
      StatCard(
        label: 'Promised date',
        icon: Icons.event_available_outlined,
        value: _tileText(
          draft.promisedDate == null
              ? 'Not set'
              : formatDate(draft.promisedDate!),
          dim: draft.promisedDate == null,
          scheme: scheme,
        ),
      ),
    ];

    final prescriptionTile = StatCard(
      label: 'Prescription',
      icon: Icons.remove_red_eye_outlined,
      value: _tileText(
        draft.hasPrescription ? 'Added' : 'None',
        dim: !draft.hasPrescription,
        scheme: scheme,
      ),
      hint: draft.prescriptionBrief,
    );

    Widget pair(int a, int b, {required bool fill, required bool wideLeft}) {
      final row = Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 12,
        children: [
          Expanded(flex: fill ? (wideLeft ? 3 : 2) : 1, child: tiles[a]),
          Expanded(flex: fill ? (wideLeft ? 2 : 3) : 1, child: tiles[b]),
        ],
      );
      return fill ? Expanded(child: row) : IntrinsicHeight(child: row);
    }

    if (!wide) {
      return ListView(
        padding: const EdgeInsets.fromLTRB(
          16,
          12,
          16,
          24 + Sizes.floatingBarClearance,
        ),
        children: [
          hero,
          const SizedBox(height: 12),
          pair(0, 1, fill: false, wideLeft: true),
          const SizedBox(height: 12),
          pair(2, 3, fill: false, wideLeft: false),
          const SizedBox(height: 12),
          prescriptionTile,
        ],
      );
    }
    return ListView(
      padding: const EdgeInsets.only(
        top: 12,
        bottom: 24 + Sizes.floatingBarClearance,
      ),
      children: [
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 16,
            children: [
              Expanded(flex: 5, child: hero),
              Expanded(
                flex: 7,
                child: Column(
                  spacing: 12,
                  children: [
                    pair(0, 1, fill: true, wideLeft: true),
                    pair(2, 3, fill: true, wideLeft: false),
                    Expanded(child: prescriptionTile),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  static Widget _tileText(
    String text, {
    bool dim = false,
    required ColorScheme scheme,
  }) => FittedBox(
    fit: BoxFit.scaleDown,
    alignment: Alignment.centerLeft,
    child: Text(
      text,
      maxLines: 1,
      style: dim ? TextStyle(color: scheme.onSurfaceVariant) : null,
    ),
  );
}
