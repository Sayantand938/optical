import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/core.dart';
import '../../../core/ui/ui.dart';
import '../domain/person.dart';
import 'choice_tile.dart';

/// The text boxes and choices every person form shares, with their state.
/// A form creates one (`late final`), puts [PersonFields] in its tree and
/// calls [dispose]. It notifies when a choice (salutation, gender) changes,
/// so the live preview beside the form can follow.
class PersonFormController extends ChangeNotifier {
  PersonFormController([Person? initial])
    : name = TextEditingController(text: initial?.fullName),
      phone1 = TextEditingController(text: initial?.phone1),
      phone2 = TextEditingController(text: initial?.phone2),
      address = TextEditingController(text: initial?.address),
      _salutation = initial?.salutation,
      _gender = initial?.gender;

  final TextEditingController name;
  final TextEditingController phone1;
  final TextEditingController phone2;
  final TextEditingController address;
  Salutation? _salutation;
  Gender? _gender;

  Salutation? get salutation => _salutation;
  set salutation(Salutation? v) {
    _salutation = v;
    notifyListeners();
  }

  Gender? get gender => _gender;
  set gender(Gender? v) {
    _gender = v;
    notifyListeners();
  }

  /// Fires when anything the preview shows changes.
  Listenable get changes => Listenable.merge([this, name, phone1]);

  @override
  void dispose() {
    name.dispose();
    phone1.dispose();
    phone2.dispose();
    address.dispose();
    super.dispose();
  }
}

/// A [FieldTile] that takes part in form validation: [validator] runs on the
/// controller's text, and its message shows under the tile.
class _TextTile extends StatelessWidget {
  const _TextTile({
    required this.icon,
    required this.label,
    required this.controller,
    this.validator,
    this.hint,
    this.keyboardType,
    this.inputFormatters,
    this.textCapitalization = TextCapitalization.none,
    this.maxLines = 1,
  });

  final IconData icon;
  final String label;
  final TextEditingController controller;
  final String? Function(String?)? validator;
  final String? hint;
  final TextInputType? keyboardType;
  final List<TextInputFormatter>? inputFormatters;
  final TextCapitalization textCapitalization;
  final int maxLines;

  @override
  Widget build(BuildContext context) => FormField<String>(
    autovalidateMode: AutovalidateMode.onUserInteraction,
    validator: validator == null ? null : (_) => validator!(controller.text),
    builder: (state) => FieldTile(
      icon: icon,
      label: label,
      controller: controller,
      hint: hint,
      errorText: state.errorText,
      keyboardType: keyboardType,
      inputFormatters: inputFormatters,
      textCapitalization: textCapitalization,
      maxLines: maxLines,
      onChanged: () => state.didChange(controller.text),
    ),
  );
}

/// A small heading over a group of tiles.
class _Section extends StatelessWidget {
  const _Section({required this.title, required this.children});
  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 12,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 4, top: 4),
          child: Text(
            title.toUpperCase(),
            style: theme.textTheme.labelSmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
              letterSpacing: 0.9,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        ...children,
      ],
    );
  }
}

/// The shared fields of a person form, in three groups (who, how to reach
/// them, and the rest). [extra] is the field that differs (age group or
/// role) and sits with the gender; give it as a [ChoiceTile].
class PersonFields extends StatelessWidget {
  const PersonFields({super.key, required this.controller, this.extra});
  final PersonFormController controller;
  final Widget? extra;

  @override
  Widget build(BuildContext context) {
    final phone1 = _TextTile(
      icon: Icons.phone_outlined,
      label: 'Phone',
      controller: controller.phone1,
      hint: '${FormatConfig.phoneDigits} digits',
      validator: phoneRequired,
      keyboardType: TextInputType.phone,
      inputFormatters: _phoneFormatters,
    );
    final phone2 = _TextTile(
      icon: Icons.phone_forwarded_outlined,
      label: 'Phone 2 (optional)',
      controller: controller.phone2,
      hint: '${FormatConfig.phoneDigits} digits',
      validator: phoneOptional,
      keyboardType: TextInputType.phone,
      inputFormatters: _phoneFormatters,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 22,
      children: [
        FadeSlideIn(
          child: _Section(
            title: 'Who',
            children: [
              ChoiceTile<Salutation>(
                icon: Icons.sell_outlined,
                label: 'Salutation',
                values: Salutation.values,
                labelOf: (s) => s.label,
                value: controller.salutation,
                onChanged: (v) => controller.salutation = v,
              ),
              _TextTile(
                icon: Icons.badge_outlined,
                label: 'Full name',
                controller: controller.name,
                hint: 'As on their ID',
                textCapitalization: TextCapitalization.words,
                validator: (v) => requiredText(v, 'Name'),
              ),
            ],
          ),
        ),
        FadeSlideIn(
          index: 1,
          child: _Section(
            title: 'Contact',
            children: [
              // Two to a row when there is room, like the stat tiles.
              LayoutBuilder(
                builder: (context, box) => box.maxWidth >= 560
                    ? Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        spacing: 12,
                        children: [
                          Expanded(child: phone1),
                          Expanded(child: phone2),
                        ],
                      )
                    : Column(spacing: 12, children: [phone1, phone2]),
              ),
              _TextTile(
                icon: Icons.location_on_outlined,
                label: 'Address (optional)',
                controller: controller.address,
                textCapitalization: TextCapitalization.sentences,
                maxLines: 4,
              ),
            ],
          ),
        ),
        FadeSlideIn(
          index: 2,
          child: _Section(
            title: 'About',
            children: [
              ?extra,
              ChoiceTile<Gender>(
                icon: Icons.person_outline_rounded,
                label: 'Gender (optional)',
                values: Gender.values,
                labelOf: (g) => g.label,
                value: controller.gender,
                allowNone: true,
                onChanged: (v) => controller.gender = v,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

final _phoneFormatters = [
  FilteringTextInputFormatter.digitsOnly,
  LengthLimitingTextInputFormatter(FormatConfig.phoneDigits),
];
