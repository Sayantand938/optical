import 'package:flutter/services.dart';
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

/// The top of every step: a bar of segments, the step count, a title and one
/// line of help.
class WizardStepHeader extends StatelessWidget {
  const WizardStepHeader({
    super.key,
    required this.step,
    required this.count,
    required this.title,
    required this.help,
  });

  final int step;
  final int count;
  final String title;
  final String help;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Semantics(
      container: true,
      label: 'Step ${step + 1} of $count: $title',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 6,
        children: [
          ExcludeSemantics(
            child: Row(
              spacing: 6,
              children: [
                for (var i = 0; i < count; i++)
                  Expanded(
                    child: AnimatedContainer(
                      duration: Timings.fast,
                      height: 4,
                      decoration: ShapeDecoration(
                        shape: const StadiumBorder(),
                        color: i <= step
                            ? scheme.primary
                            : scheme.outlineVariant,
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          ExcludeSemantics(
            child: Text(
              'STEP ${step + 1} OF $count',
              style: theme.textTheme.labelSmall?.copyWith(
                color: scheme.primary,
                letterSpacing: 1.2,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          Text(
            title,
            style: theme.textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          Text(
            help,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

/// A rule a step could not pass, shown above its fields.
class WizardError extends StatelessWidget {
  const WizardError(this.message, {super.key});
  final String message;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: ShapeDecoration(
        color: scheme.errorContainer,
        shape: squircle(Radii.medium),
      ),
      child: Row(
        spacing: 10,
        children: [
          Icon(
            Icons.error_outline_rounded,
            size: 20,
            color: scheme.onErrorContainer,
          ),
          Expanded(
            child: Text(
              message,
              style: TextStyle(color: scheme.onErrorContainer),
            ),
          ),
        ],
      ),
    );
  }
}

/// Back and Next (or Create) floating over the bottom of the page. Put it
/// in a [Stack] over the content and leave [Sizes.floatingBarClearance]
/// under the content, so the last field can scroll clear of it.
class WizardBottomBar extends StatelessWidget {
  const WizardBottomBar({
    super.key,
    required this.canGoBack,
    required this.last,
    required this.busy,
    required this.onBack,
    required this.onNext,
    this.maxWidth = Sizes.contentMax,
    this.sidePadding = 16,
    this.nextLabel,
    this.nextIcon,
  });

  final bool canGoBack;
  final bool last;
  final bool busy;
  final VoidCallback onBack;
  final VoidCallback onNext;
  final double maxWidth;

  /// Space at each side, to line the buttons up with the content above.
  final double sidePadding;

  /// Replace "Next" / "Create order" (e.g. "Save").
  final String? nextLabel;
  final IconData? nextIcon;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final dark = Theme.of(context).brightness == Brightness.dark;

    /// A soft shadow so a button reads as floating over whatever scrolls
    /// beneath it.
    Widget lifted(Widget button) => DecoratedBox(
      decoration: ShapeDecoration(
        shape: squircle(Radii.medium),
        shadows: [
          BoxShadow(
            color: Colors.black.withValues(alpha: dark ? 0.5 : 0.22),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: button,
    );

    return SafeArea(
      top: false,
      child: ContentWidth(
        maxWidth: maxWidth,
        child: Padding(
          padding: EdgeInsets.fromLTRB(sidePadding, 12, sidePadding, 14),
          child: Row(
            children: [
              if (canGoBack)
                lifted(
                  FilledButton.icon(
                    style: FilledButton.styleFrom(
                      minimumSize: const Size(0, 48),
                      backgroundColor: scheme.surfaceContainerHighest,
                      foregroundColor: scheme.onSurface,
                    ),
                    onPressed: busy ? null : onBack,
                    icon: const Icon(Icons.arrow_back_rounded),
                    label: const Text('Back'),
                  ),
                ),
              const Spacer(),
              lifted(
                FilledButton.icon(
                  style: FilledButton.styleFrom(
                    minimumSize: const Size(150, 48),
                  ),
                  onPressed: busy ? null : onNext,
                  icon: Icon(
                    nextIcon ??
                        (last
                            ? Icons.check_rounded
                            : Icons.arrow_forward_rounded),
                  ),
                  iconAlignment: last || nextIcon != null
                      ? IconAlignment.start
                      : IconAlignment.end,
                  label: Text(nextLabel ?? (last ? 'Create order' : 'Next')),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The shop's own order id, typed in a tile that matches [WizardDateTile].
/// [hint] shows while it is blank.
class WizardNumberTile extends StatelessWidget {
  const WizardNumberTile({
    super.key,
    required this.label,
    required this.controller,
    required this.onChanged,
    this.hint,
    this.helper,
    this.errorText,
  });

  final String label;
  final TextEditingController controller;
  final VoidCallback onChanged;
  final String? hint;
  final String? helper;
  final String? errorText;

  @override
  Widget build(BuildContext context) => FieldTile(
    icon: Icons.tag,
    label: label,
    controller: controller,
    onChanged: onChanged,
    hint: hint,
    helper: helper,
    errorText: errorText,
    keyboardType: TextInputType.number,
    inputFormatters: [
      FilteringTextInputFormatter.digitsOnly,
      LengthLimitingTextInputFormatter(9),
    ],
  );
}

/// A date you tap to change: icon, label, value, and a clear button when the
/// date is optional.
class WizardDateTile extends StatelessWidget {
  const WizardDateTile({
    super.key,
    required this.label,
    required this.value,
    required this.onChanged,
    this.icon = Icons.event_outlined,
    this.allowClear = false,
    this.errorText,
  });

  final String label;
  final DateTime? value;
  final ValueChanged<DateTime?> onChanged;
  final IconData icon;
  final bool allowClear;
  final String? errorText;

  Future<void> _pick(BuildContext context) async {
    final today = dateOnly(DateTime.now());
    final picked = await showDatePicker(
      context: context,
      initialDate: value ?? today,
      firstDate: DateTime(2000),
      lastDate: DateTime(today.year + 5),
    );
    if (picked != null) onChanged(dateOnly(picked));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final error = errorText != null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 6,
      children: [
        Pressable(
          radius: Radii.medium,
          semanticLabel:
              '$label, ${value == null ? 'not set' : formatDate(value!)}',
          onTap: () => _pick(context),
          child: Container(
            padding: const EdgeInsets.fromLTRB(14, 12, 8, 12),
            decoration: ShapeDecoration(
              color: scheme.surfaceContainerLowest,
              shape: squircle(
                Radii.medium,
                side: BorderSide(
                  color: error ? scheme.error : scheme.outlineVariant,
                ),
              ),
            ),
            child: Row(
              spacing: 14,
              children: [
                Container(
                  width: 40,
                  height: 40,
                  alignment: Alignment.center,
                  decoration: ShapeDecoration(
                    color: scheme.surfaceContainer,
                    shape: squircle(Radii.small),
                  ),
                  child: Icon(icon, size: 20, color: scheme.onSurfaceVariant),
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        label,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                      Text(
                        value == null ? 'Not set' : formatDate(value!),
                        style: theme.textTheme.titleSmall?.copyWith(
                          color: value == null ? scheme.onSurfaceVariant : null,
                        ),
                      ),
                    ],
                  ),
                ),
                if (allowClear && value != null)
                  IconButton(
                    tooltip: 'Clear',
                    icon: const Icon(Icons.close_rounded, size: 20),
                    onPressed: () => onChanged(null),
                  )
                else
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: Icon(
                      Icons.expand_more_rounded,
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
              ],
            ),
          ),
        ),
        if (error)
          Padding(
            padding: const EdgeInsets.only(left: 14),
            child: Text(
              errorText!,
              style: theme.textTheme.bodySmall?.copyWith(color: scheme.error),
            ),
          ),
      ],
    );
  }
}

/// A small caption above a group of choices.
class WizardLabel extends StatelessWidget {
  const WizardLabel(this.text, {super.key, this.hint});
  final String text;
  final String? hint;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;
    return Text.rich(
      TextSpan(
        children: [
          TextSpan(text: text, style: theme.textTheme.titleSmall),
          if (hint != null)
            TextSpan(
              text: '  $hint',
              style: theme.textTheme.bodySmall?.copyWith(color: muted),
            ),
        ],
      ),
    );
  }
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
