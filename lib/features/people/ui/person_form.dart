import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/core.dart';
import '../../../core/ui/ui.dart';
import '../domain/person.dart';
import 'person_fields.dart';
import 'person_preview.dart';

export 'person_fields.dart' show PersonFields, PersonFormController;

/// The whole form page body: the shared fields, [extra], and a floating Save
/// bar. On wide windows a live identity tile (the name as typed, phone and
/// gender) sits beside the fields.
///
/// [noun] (lower case, "customer") and [detail] (the age group or role
/// picked so far) only feed that tile. Scrolling content leaves room for the
/// bar at the bottom.
class PersonFormView extends StatelessWidget {
  const PersonFormView({
    super.key,
    required this.formKey,
    required this.controller,
    required this.busy,
    required this.onSave,
    this.extra,
    this.noun = 'person',
    this.detail,
  });

  final GlobalKey<FormState> formKey;
  final PersonFormController controller;
  final bool busy;
  final VoidCallback onSave;
  final Widget? extra;
  final String noun;
  final String? detail;

  @override
  Widget build(BuildContext context) {
    final wide = isWideLayout(context);
    final side = wide ? 32.0 : 16.0;
    final fields = PersonFields(controller: controller, extra: extra);
    return Form(
      key: formKey,
      child: Stack(
        children: [
          Positioned.fill(
            child: ListView(
              padding: EdgeInsets.fromLTRB(
                side,
                8,
                side,
                24 + Sizes.floatingBarClearance,
              ),
              children: [
                if (wide)
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: 20,
                    children: [
                      Expanded(
                        flex: 5,
                        child: FadeSlideIn(
                          child: PersonPreview(
                            controller: controller,
                            noun: noun,
                            detail: detail,
                          ),
                        ),
                      ),
                      Expanded(flex: 7, child: fields),
                    ],
                  )
                else
                  fields,
              ],
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: SaveBar(busy: busy, onSave: onSave, side: side),
          ),
        ],
      ),
    );
  }
}

/// The Save button, floating over the bottom of the form.
class SaveBar extends StatelessWidget {
  const SaveBar({
    super.key,
    required this.busy,
    required this.onSave,
    required this.side,
  });
  final bool busy;
  final VoidCallback onSave;
  final double side;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final dark = Theme.of(context).brightness == Brightness.dark;
    final wide = isWideLayout(context);
    final button = DecoratedBox(
      decoration: ShapeDecoration(
        shape: squircle(Radii.medium),
        shadows: [
          BoxShadow(
            color: scheme.shadow.withValues(alpha: dark ? 0.5 : 0.22),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: FilledButton.icon(
        style: FilledButton.styleFrom(minimumSize: Size(wide ? 150 : 0, 48)),
        onPressed: busy ? null : onSave,
        icon: const Icon(Icons.check_rounded),
        label: const Text('Save'),
      ),
    );
    return SafeArea(
      top: false,
      child: Padding(
        padding: EdgeInsets.fromLTRB(side, 12, side, 14),
        child: Row(
          children: [
            if (wide) const Spacer(),
            if (wide) button else Expanded(child: button),
          ],
        ),
      ),
    );
  }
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
