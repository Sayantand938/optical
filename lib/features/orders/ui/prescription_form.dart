import 'package:material_ui/material_ui.dart';

import '../../../core/core.dart';
import '../../../core/ui/ui.dart';
import '../domain/prescription.dart';
import 'prescription_eye_card.dart';
import 'prescription_pickers.dart';
import 'wizard_tiles.dart';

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
    final right = EyeCard(
      id: 'right',
      title: 'Right eye',
      eye: _v.right,
      onChanged: _setRight,
    );
    final left = EyeCard(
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
          RxSection(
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
                        RxCell(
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
                        RxCell(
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
                        RxCell(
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
                          children: [RxColumnHead(label), cell],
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
          RxSection(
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
          RxSection(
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
