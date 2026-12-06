import 'package:material_ui/material_ui.dart';

import '../../../core/core.dart';
import '../../../core/ui/ui.dart';

/// A pick-one field dressed like a [FieldTile]: an icon box, a small label
/// and the choices as pills. Replaces the dropdown for short lists.
///
/// It is a [FormField], so a required one (the default) fails validation
/// until something is picked and shows "<label> is required" under it. With
/// [allowNone], tapping the picked pill clears it again.
class ChoiceTile<T> extends FormField<T> {
  ChoiceTile({
    super.key,
    required IconData icon,
    required String label,
    required List<T> values,
    required String Function(T) labelOf,
    required T? value,
    required ValueChanged<T?> onChanged,
    bool allowNone = false,
  }) : super(
         initialValue: value,
         autovalidateMode: AutovalidateMode.onUserInteraction,
         validator: allowNone
             ? null
             : (v) => v == null ? '$label is required' : null,
         builder: (state) {
           final theme = Theme.of(state.context);
           final scheme = theme.colorScheme;
           final error = state.errorText;
           void pick(T v) {
             final next = allowNone && state.value == v ? null : v;
             state.didChange(next);
             onChanged(next);
           }

           return Column(
             crossAxisAlignment: CrossAxisAlignment.start,
             spacing: 6,
             children: [
               Container(
                 padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
                 decoration: ShapeDecoration(
                   color: scheme.surfaceContainerLowest,
                   shape: squircle(
                     Radii.medium,
                     side: BorderSide(
                       color: error != null
                           ? scheme.error
                           : scheme.outlineVariant,
                     ),
                   ),
                 ),
                 child: Row(
                   crossAxisAlignment: CrossAxisAlignment.start,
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
                         icon,
                         size: 20,
                         color: scheme.onSurfaceVariant,
                       ),
                     ),
                     Expanded(
                       child: Column(
                         crossAxisAlignment: CrossAxisAlignment.start,
                         spacing: 8,
                         children: [
                           Text(
                             label,
                             style: theme.textTheme.bodySmall?.copyWith(
                               color: scheme.onSurfaceVariant,
                             ),
                           ),
                           Wrap(
                             spacing: 8,
                             runSpacing: 8,
                             children: [
                               for (final v in values)
                                 FilterPill(
                                   label: labelOf(v),
                                   selected: state.value == v,
                                   onChanged: (_) => pick(v),
                                 ),
                             ],
                           ),
                         ],
                       ),
                     ),
                   ],
                 ),
               ),
               if (error != null)
                 Padding(
                   padding: const EdgeInsets.only(left: 14),
                   child: Text(
                     error,
                     style: theme.textTheme.bodySmall?.copyWith(
                       color: scheme.error,
                     ),
                   ),
                 ),
             ],
           );
         },
       );
}
