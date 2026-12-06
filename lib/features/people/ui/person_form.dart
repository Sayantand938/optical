import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/core.dart';
import '../../../core/ui/ui.dart';
import '../domain/person.dart';

/// The text boxes and choices every person form shares, with their state.
/// A form creates one in `initState`-time (`late final`), puts [PersonFields]
/// in its tree and calls [dispose].
class PersonFormController {
  PersonFormController([Person? initial])
    : name = TextEditingController(text: initial?.fullName),
      phone1 = TextEditingController(text: initial?.phone1),
      phone2 = TextEditingController(text: initial?.phone2),
      address = TextEditingController(text: initial?.address),
      salutation = initial?.salutation,
      gender = initial?.gender;

  final TextEditingController name;
  final TextEditingController phone1;
  final TextEditingController phone2;
  final TextEditingController address;
  Salutation? salutation;
  Gender? gender;

  void dispose() {
    name.dispose();
    phone1.dispose();
    phone2.dispose();
    address.dispose();
  }
}

/// The shared fields of a person form. [extra] is the field that differs
/// (age group or role) and sits under the phone numbers.
class PersonFields extends StatelessWidget {
  const PersonFields({super.key, required this.controller, this.extra});
  final PersonFormController controller;
  final Widget? extra;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: 16,
    children: [
      ChoiceField<Salutation>(
        label: 'Salutation',
        values: Salutation.values,
        labelOf: (s) => s.label,
        value: controller.salutation,
        onChanged: (v) => controller.salutation = v,
      ),
      TextFormField(
        controller: controller.name,
        decoration: const InputDecoration(labelText: 'Full name'),
        textCapitalization: TextCapitalization.words,
        validator: (v) => requiredText(v, 'Name'),
      ),
      PhoneField(
        controller: controller.phone1,
        label: 'Phone',
        validator: phoneRequired,
      ),
      PhoneField(
        controller: controller.phone2,
        label: 'Phone 2 (optional)',
        validator: phoneOptional,
      ),
      ?extra,
      ChoiceField<Gender>(
        label: 'Gender',
        values: Gender.values,
        labelOf: (g) => g.label,
        value: controller.gender,
        allowNone: true,
        onChanged: (v) => controller.gender = v,
      ),
      TextFormField(
        controller: controller.address,
        decoration: const InputDecoration(labelText: 'Address (optional)'),
        textCapitalization: TextCapitalization.sentences,
        minLines: 2,
        maxLines: 4,
      ),
    ],
  );
}

/// The whole form body: the shared fields, [extra], and a Save button.
class PersonFormView extends StatelessWidget {
  const PersonFormView({
    super.key,
    required this.formKey,
    required this.controller,
    required this.busy,
    required this.onSave,
    this.extra,
  });

  final GlobalKey<FormState> formKey;
  final PersonFormController controller;
  final bool busy;
  final VoidCallback onSave;
  final Widget? extra;

  @override
  Widget build(BuildContext context) => Form(
    key: formKey,
    child: ListView(
      padding: const EdgeInsets.all(16),
      children: [
        PersonFields(controller: controller, extra: extra),
        const SizedBox(height: 24),
        FilledButton(
          onPressed: busy ? null : onSave,
          child: const Text('Save'),
        ),
      ],
    ),
  );
}

/// Saves a person from a form: warns about a likely duplicate, saves, then
/// calls [onSaved] or leaves the page for [listRoute]. Does nothing if the
/// user cancels the duplicate warning. Errors propagate: run it with
/// `BusyRunner.runBusy` so they are shown.
Future<void> savePerson<T extends Person>(
  BuildContext context, {
  required T person,
  required String noun,
  required String listRoute,
  required Future<List<Person>> Function() findDuplicates,
  required Future<void> Function() save,
  ValueChanged<T>? onSaved,
}) async {
  final dupes = await findDuplicates();
  if (dupes.isNotEmpty) {
    if (!context.mounted) return;
    final proceed = await confirm(
      context,
      title: 'Possible duplicate',
      message:
          'A $noun named ${dupes.first.fullName} with phone '
          '${dupes.first.phone1} already exists. Save anyway?',
      confirmLabel: 'Save anyway',
    );
    if (!proceed) return;
  }
  await save();
  if (!context.mounted) return;
  if (onSaved != null) {
    onSaved(person);
  } else if (context.canPop()) {
    context.pop();
  } else {
    context.go(listRoute);
  }
}
