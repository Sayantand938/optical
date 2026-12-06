import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:uuid/uuid.dart';

import '../../../core/core.dart';
import '../../../core/ui/ui.dart';
import '../../people/people.dart';
import '../domain/consultant.dart';
import 'consultant_providers.dart';

/// Add (`consultantId == null`) or edit a consultant.
class ConsultantFormPage extends StatelessWidget {
  const ConsultantFormPage({super.key, this.consultantId});
  final String? consultantId;

  @override
  Widget build(BuildContext context) => PersonPage<Consultant>(
    noun: 'consultant',
    id: consultantId,
    listRoute: '/consultants',
    lookup: (ref, id) => ref.watch(consultantByIdProvider(id)),
    archive: (ref, id, role) =>
        ref.read(consultantRepositoryProvider).archive(id, role),
    formFor: (c) => ConsultantForm(initial: c),
  );
}

/// Reusable so the order wizard can add a consultant inline.
class ConsultantForm extends ConsumerStatefulWidget {
  const ConsultantForm({super.key, this.initial, this.onSaved});
  final Consultant? initial;

  /// Called after saving. Defaults to leaving the page.
  final ValueChanged<Consultant>? onSaved;

  @override
  ConsumerState<ConsultantForm> createState() => _ConsultantFormState();
}

class _ConsultantFormState extends ConsumerState<ConsultantForm>
    with BusyRunner {
  final _form = GlobalKey<FormState>();
  late final _person = PersonFormController(widget.initial);
  late ConsultantRole? _role = widget.initial?.role;

  @override
  void dispose() {
    _person.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    final repo = ref.read(consultantRepositoryProvider);
    final consultant = Consultant(
      id: widget.initial?.id ?? const Uuid().v4(),
      salutation: _person.salutation!,
      fullName: _person.name.text.trim(),
      phone1: _person.phone1.text.trim(),
      phone2: _person.phone2.text.trim(),
      address: _person.address.text.trim(),
      gender: _person.gender,
      role: _role!,
    );
    await runBusy(
      () => savePerson<Consultant>(
        context,
        person: consultant,
        noun: 'consultant',
        listRoute: '/consultants',
        findDuplicates: () => repo.findDuplicates(
          fullName: consultant.fullName,
          phone: consultant.phone1,
          excludeId: consultant.id,
        ),
        save: () => repo.save(consultant),
        onSaved: widget.onSaved,
      ),
    );
  }

  @override
  Widget build(BuildContext context) => PersonFormView(
    formKey: _form,
    controller: _person,
    busy: busy,
    onSave: _save,
    noun: 'consultant',
    detail: _role?.label,
    extra: ChoiceTile<ConsultantRole>(
      icon: Icons.medical_services_outlined,
      label: 'Role',
      values: ConsultantRole.values,
      labelOf: (r) => r.label,
      value: _role,
      onChanged: (v) => setState(() => _role = v),
    ),
  );
}
