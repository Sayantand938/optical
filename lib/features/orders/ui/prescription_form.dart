import 'package:material_ui/material_ui.dart';

import '../../../core/core.dart';
import '../../../core/ui/ui.dart';
import '../domain/prescription.dart';
import 'order_wizard_widgets.dart';
import 'prescription_pickers.dart';

/// Width of the row-label column (D, N, ADD, CL) in an eye card.
const _labelWidth = 40.0;

/// Page width from which the two eyes sit side by side.
const _twoEyesFrom = 700.0;

/// The prescription fields, as in the old app: the date, a card per eye
/// (distance, near, addition, contact lens), PD, medicine and notes.
///
/// It keeps no copy of the numbers: it shows [value] and reports each change
/// through [onChanged]. Give it a new key to reset the text boxes when
/// [value] is replaced from outside.
class PrescriptionForm extends StatefulWidget {
  const PrescriptionForm({
    super.key,
    required this.value,
    required this.onChanged,
  });

  final Prescription value;
  final ValueChanged<Prescription> onChanged;

  @override
  State<PrescriptionForm> createState() => _PrescriptionFormState();
}

class _PrescriptionFormState extends State<PrescriptionForm> {
  late final _medicine = TextEditingController(text: widget.value.medicine);
  late final _notes = TextEditingController(text: widget.value.notes);

  /// Left eye mirrors the right. Starts on when a saved prescription already
  /// has the same values for both.
  late bool _same =
      !widget.value.right.isEmpty && widget.value.right == widget.value.left;

  Prescription get _v => widget.value;

  void _setSame(bool on) {
    setState(() => _same = on);
    if (on) widget.onChanged(_v.copyWith(left: _v.right));
  }

  /// The right eye changed; the left follows while they are tied together.
  void _setRight(EyePrescription e) => widget.onChanged(
    _same ? _v.copyWith(right: e, left: e) : _v.copyWith(right: e),
  );

  @override
  void dispose() {
    _medicine.dispose();
    _notes.dispose();
    super.dispose();
  }

  Future<void> _pickPd({
    required String title,
    required int? current,
    required int min,
    required int max,
    required int start,
    required Prescription Function(int? value) apply,
  }) async {
    final r = await pickPd(
      context,
      title: title,
      value: current,
      min: min,
      max: max,
      start: start,
    );
    if (r != null) widget.onChanged(apply(r.value));
  }

  @override
  Widget build(BuildContext context) {
    final right = _EyeCard(
      id: 'right',
      title: 'Right eye',
      eye: _v.right,
      onChanged: _setRight,
    );
    final left = _EyeCard(
      id: 'left',
      title: 'Left eye',
      eye: _v.left,
      onChanged: (e) => widget.onChanged(_v.copyWith(left: e)),
      // Follows the right eye, so there is nothing to pick here.
      locked: _same,
    );
    return LayoutBuilder(
      builder: (context, box) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 16,
        children: [
          WizardDateTile(
            label: 'Prescription date',
            value: _v.date,
            onChanged: (d) => widget.onChanged(_v.copyWith(date: d)),
          ),
          _SameEyesSwitch(value: _same, onChanged: _setSame),
          if (box.maxWidth >= _twoEyesFrom)
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 16,
              children: [
                Expanded(child: right),
                Expanded(child: left),
              ],
            )
          else ...[
            right,
            left,
          ],
          _Section(
            icon: Icons.straighten_rounded,
            title: 'PD (mm)',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 12,
              children: [
                Row(
                  spacing: 8,
                  children: [
                    for (final (label, cell) in [
                      (
                        'RIGHT',
                        _RxCell(
                          label: 'Right PD',
                          text: _v.pdRight == null
                              ? null
                              : formatPd(_v.pdRight!),
                          onTap: () => _pickPd(
                            title: 'PD · Right eye',
                            current: _v.pdRight,
                            min: 200,
                            max: 400,
                            start: 320,
                            apply: (x) => _v.copyWith(pdRight: () => x),
                          ),
                        ),
                      ),
                      (
                        'LEFT',
                        _RxCell(
                          label: 'Left PD',
                          text: _v.pdLeft == null ? null : formatPd(_v.pdLeft!),
                          onTap: () => _pickPd(
                            title: 'PD · Left eye',
                            current: _v.pdLeft,
                            min: 200,
                            max: 400,
                            start: 320,
                            apply: (x) => _v.copyWith(pdLeft: () => x),
                          ),
                        ),
                      ),
                      (
                        'TOTAL',
                        _RxCell(
                          label: 'Total PD',
                          text: _v.pdTotalShown == null
                              ? null
                              : formatPd(_v.pdTotalShown!),
                          // Worked out from the eyes, so not picked.
                          derived: _v.pdTotalDerived,
                          onTap: () => _pickPd(
                            title: 'PD · Total',
                            current: _v.pdTotal,
                            min: 400,
                            max: 800,
                            start: 640,
                            apply: (x) => _v.copyWith(pdTotal: () => x),
                          ),
                        ),
                      ),
                    ])
                      Expanded(
                        child: Column(
                          spacing: 6,
                          children: [_ColumnHead(label), cell],
                        ),
                      ),
                  ],
                ),
                Text(
                  'Pick the total, or each eye\'s PD and the total is worked '
                  'out.',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          _Section(
            icon: Icons.medication_outlined,
            title: 'Prescribe medicine',
            child: FieldTile(
              icon: Icons.medication_outlined,
              label: 'Medicine',
              controller: _medicine,
              hint: 'e.g. Lubricant eye drops, 1 drop 4 times a day',
              maxLines: 4,
              textCapitalization: TextCapitalization.sentences,
              onChanged: () =>
                  widget.onChanged(_v.copyWith(medicine: _medicine.text)),
            ),
          ),
          _Section(
            icon: Icons.notes_rounded,
            title: 'Notes',
            child: FieldTile(
              icon: Icons.edit_note_rounded,
              label: 'Notes',
              controller: _notes,
              hint: 'Anything else worth remembering',
              maxLines: 4,
              textCapitalization: TextCapitalization.sentences,
              onChanged: () =>
                  widget.onChanged(_v.copyWith(notes: _notes.text)),
            ),
          ),
        ],
      ),
    );
  }
}

/// A titled card, like the other cards on the order page.
class _Section extends StatelessWidget {
  const _Section({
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

class _ColumnHead extends StatelessWidget {
  const _ColumnHead(this.text);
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
class _EyeCard extends StatelessWidget {
  const _EyeCard({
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
      child: _RxCell(
        key: ValueKey('$id-${f.name}'),
        label: '$title $what ${f.label}',
        text: eye.text(f),
        onTap: locked ? null : () => _pick(context, f, what),
      ),
    );

    Widget derived(String what, String? text) => Expanded(
      child: _RxCell(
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
      child: _Section(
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
                  Expanded(child: _ColumnHead(h)),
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
class _RxCell extends StatelessWidget {
  const _RxCell({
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

/// "Same for both eyes": a tile with a switch, in the look of the date tile.
class _SameEyesSwitch extends StatelessWidget {
  const _SameEyesSwitch({required this.value, required this.onChanged});
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Pressable(
      radius: Radii.medium,
      semanticLabel: 'Same for both eyes, ${value ? 'on' : 'off'}',
      onTap: () => onChanged(!value),
      child: Container(
        padding: const EdgeInsets.fromLTRB(14, 10, 10, 10),
        decoration: ShapeDecoration(
          color: scheme.surfaceContainerLowest,
          shape: squircle(
            Radii.medium,
            side: BorderSide(color: scheme.outlineVariant),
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
              child: Icon(
                Icons.link_rounded,
                size: 20,
                color: scheme.onSurfaceVariant,
              ),
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Same for both eyes', style: theme.textTheme.titleSmall),
                  Text(
                    'The left eye copies the right.',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            ExcludeSemantics(
              child: Switch(
                key: const ValueKey('same-eyes'),
                value: value,
                onChanged: onChanged,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
