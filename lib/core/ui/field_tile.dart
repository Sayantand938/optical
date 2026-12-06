import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../theme.dart';

/// A text field dressed like the app's other tiles: an icon box, a small
/// label and the value in bold. [helper] is a note under it, replaced by
/// [errorText] (which also turns the border red). Not a [FormField]: callers
/// check their values and pass the error in.
class FieldTile extends StatelessWidget {
  const FieldTile({
    super.key,
    required this.icon,
    required this.label,
    required this.controller,
    this.onChanged,
    this.hint,
    this.helper,
    this.errorText,
    this.readOnly = false,
    this.keyboardType,
    this.inputFormatters,
    this.textCapitalization = TextCapitalization.none,
    this.maxLines = 1,
  });

  final IconData icon;
  final String label;
  final TextEditingController controller;
  final VoidCallback? onChanged;
  final String? hint;
  final String? helper;
  final String? errorText;

  /// Shown as normal text, not greyed out, but cannot be edited.
  final bool readOnly;
  final TextInputType? keyboardType;
  final List<TextInputFormatter>? inputFormatters;
  final TextCapitalization textCapitalization;

  /// More than one makes the field a small text area (it grows to this many).
  final int maxLines;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final error = errorText != null;
    final note = errorText ?? helper;
    final multiline = maxLines > 1;
    final valueStyle = theme.textTheme.titleSmall?.copyWith(
      fontFeatures: tabularFigures,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 6,
      children: [
        Container(
          padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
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
            crossAxisAlignment: multiline
                ? CrossAxisAlignment.start
                : CrossAxisAlignment.center,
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
                    TextField(
                      controller: controller,
                      readOnly: readOnly,
                      keyboardType: multiline
                          ? TextInputType.multiline
                          : keyboardType,
                      inputFormatters: inputFormatters,
                      textCapitalization: textCapitalization,
                      minLines: 1,
                      maxLines: maxLines,
                      style: valueStyle,
                      decoration: InputDecoration(
                        isDense: true,
                        filled: false,
                        border: InputBorder.none,
                        enabledBorder: InputBorder.none,
                        focusedBorder: InputBorder.none,
                        errorBorder: InputBorder.none,
                        focusedErrorBorder: InputBorder.none,
                        contentPadding: EdgeInsets.zero,
                        hintText: hint,
                        hintStyle: valueStyle?.copyWith(
                          color: scheme.onSurfaceVariant.withValues(alpha: 0.7),
                          fontWeight: FontWeight.w400,
                        ),
                      ),
                      onChanged: onChanged == null ? null : (_) => onChanged!(),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        if (note != null)
          Padding(
            padding: const EdgeInsets.only(left: 14),
            child: Text(
              note,
              style: theme.textTheme.bodySmall?.copyWith(
                color: error ? scheme.error : scheme.onSurfaceVariant,
              ),
            ),
          ),
      ],
    );
  }
}
