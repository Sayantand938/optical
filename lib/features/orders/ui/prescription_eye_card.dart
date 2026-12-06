import 'package:material_ui/material_ui.dart';

import '../../../core/core.dart';
import '../../../core/ui/ui.dart';
import '../domain/prescription.dart';
import 'prescription_pickers.dart';

/// Width of the row-label column (D, N, ADD, CL) in an eye card.
const _labelWidth = 40.0;

/// A titled card, like the other cards on the order page.
class RxSection extends StatelessWidget {
  const RxSection({
    super.key,
    required this.icon,
    required this.title,
    required this.child,
    this.trailing,
  });
  final IconData icon;
  final String title;
  final Widget child;

  /// At the end of the title row, e.g. a Clear button.
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
      decoration: cardDecoration(context),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 14,
        children: [
          Row(
            spacing: 10,
            children: [
              Icon(icon, size: 22, color: scheme.primary),
              Expanded(
                child: Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              ?trailing,
            ],
          ),
          child,
        ],
      ),
    );
  }
}

class RxColumnHead extends StatelessWidget {
  const RxColumnHead(this.text, {super.key});
  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Text(
      text,
      textAlign: TextAlign.center,
      style: theme.textTheme.labelMedium?.copyWith(
        color: theme.colorScheme.onSurfaceVariant,
        letterSpacing: 1,
        fontWeight: FontWeight.w700,
      ),
    );
  }
}

/// Distance, near, addition and contact-lens rows for one eye.
class EyeCard extends StatelessWidget {
  const EyeCard({
    super.key,
    required this.id,
    required this.title,
    required this.eye,
    required this.onChanged,
    this.locked = false,
  });

  /// Shows the values but cannot be changed (the left eye while it copies
  /// the right).
  final bool locked;

  /// `right` or `left`; part of each cell's key.
  final String id;
  final String title;
  final EyePrescription eye;
  final ValueChanged<EyePrescription> onChanged;

  Future<void> _pick(BuildContext context, RxField field, String what) async {
    final heading = '$title · $what ${field.label}';
    switch (field.kind) {
      case RxKind.power:
        final r = await pickPower(
          context,
          title: heading,
          value: eye[field] as int?,
          maxWhole: field == RxField.cyl || field == RxField.clCyl ? 10 : 20,
        );
        if (r != null) onChanged(eye.set(field, r.value));
      case RxKind.addition:
        final r = await pickPower(
          context,
          title: '$title · Addition',
          value: eye.addition,
          signed: false,
          maxWhole: 4,
        );
        if (r != null) onChanged(eye.set(field, r.value));
      case RxKind.axis:
        final r = await pickAxis(
          context,
          title: heading,
          value: eye[field] as int?,
        );
        if (r != null) onChanged(eye.set(field, r.value));
      case RxKind.acuity:
      case RxKind.nearAcuity:
        final r = await pickChoice(
          context,
          title: heading,
          options: field.kind == RxKind.acuity
              ? distanceAcuities
              : nearAcuities,
          value: eye[field] as String?,
        );
        if (r != null) onChanged(eye.set(field, r.value));
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    Widget rowLabel(String short, String full) => SizedBox(
      width: _labelWidth,
      child: Semantics(
        label: full,
        excludeSemantics: true,
        child: Text(
          short,
          style: theme.textTheme.titleSmall?.copyWith(
            fontStyle: FontStyle.italic,
            fontWeight: FontWeight.w800,
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ),
    );

    Widget cell(String what, RxField f) => Expanded(
      child: RxCell(
        key: ValueKey('$id-${f.name}'),
        label: '$title $what ${f.label}',
        text: eye.text(f),
        onTap: locked ? null : () => _pick(context, f, what),
      ),
    );

    Widget derived(String what, String? text) => Expanded(
      child: RxCell(
        key: ValueKey('$id-near-${what.split(' ').last.toLowerCase()}'),
        label: '$title $what',
        text: text,
        derived: true,
      ),
    );

    Widget row(String short, String full, List<Widget> cells) =>
        Row(spacing: 6, children: [rowLabel(short, full), ...cells]);

    return Opacity(
      opacity: locked ? 0.6 : 1,
      child: RxSection(
        icon: Icons.remove_red_eye_outlined,
        title: locked ? '$title · same as right' : title,
        trailing: locked || eye.isEmpty
            ? null
            : TextButton.icon(
                key: ValueKey('$id-clear'),
                style: TextButton.styleFrom(
                  visualDensity: VisualDensity.compact,
                ),
                onPressed: () => onChanged(const EyePrescription()),
                icon: const Icon(Icons.layers_clear_outlined, size: 18),
                label: const Text('Clear'),
              ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 8,
          children: [
            Row(
              spacing: 6,
              children: [
                const SizedBox(width: _labelWidth),
                for (final h in const ['SPH', 'CYL', 'AXIS', 'VA'])
                  Expanded(child: RxColumnHead(h)),
              ],
            ),
            row('D', 'Distance', [
              cell('Distance', RxField.sph),
              cell('Distance', RxField.cyl),
              cell('Distance', RxField.axis),
              cell('Distance', RxField.va),
            ]),
            row('N', 'Near', [
              derived(
                'Near SPH',
                eye.nearSph == null ? null : formatPower(eye.nearSph!),
              ),
              derived(
                'Near CYL',
                eye.nearCyl == null ? null : formatPower(eye.nearCyl!),
              ),
              derived(
                'Near AXIS',
                eye.nearAxis == null ? null : formatAxis(eye.nearAxis!),
              ),
              cell('Near', RxField.nearVa),
            ]),
            row('ADD', 'Addition', [
              cell('Addition', RxField.addition),
              Expanded(
                flex: 3,
                child: Text(
                  'Near row = distance + ADD',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
            ]),
            row('CL', 'Contact lens', [
              cell('Contact lens', RxField.clSph),
              cell('Contact lens', RxField.clCyl),
              cell('Contact lens', RxField.clAxis),
              cell('Contact lens', RxField.clVa),
            ]),
          ],
        ),
      ),
    );
  }
}

/// One value in a grid. Tap to pick it. [derived] cells are worked out from
/// others: plain text, nothing to tap.
class RxCell extends StatelessWidget {
  const RxCell({
    super.key,
    required this.label,
    required this.text,
    this.onTap,
    this.derived = false,
  });

  final String label;
  final String? text;
  final VoidCallback? onTap;
  final bool derived;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final empty = text == null;
    final content = SizedBox(
      height: 48,
      child: Center(
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            text ?? '–',
            maxLines: 1,
            style: theme.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w700,
              fontFeatures: tabularFigures,
              color: empty || derived ? scheme.onSurfaceVariant : null,
            ),
          ),
        ),
      ),
    );
    if (derived) {
      return Semantics(
        label: '$label, ${text ?? 'not set'}, worked out',
        excludeSemantics: true,
        child: content,
      );
    }
    return Pressable(
      radius: Radii.small,
      semanticLabel: '$label, ${text ?? 'not set'}',
      onTap: onTap,
      child: DecoratedBox(
        decoration: ShapeDecoration(
          color: scheme.surfaceContainerHigh,
          shape: squircle(
            Radii.small,
            side: BorderSide(color: scheme.outlineVariant),
          ),
        ),
        child: content,
      ),
    );
  }
}
