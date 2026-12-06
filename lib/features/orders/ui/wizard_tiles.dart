import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/core.dart';
import '../../../core/ui/ui.dart';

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
