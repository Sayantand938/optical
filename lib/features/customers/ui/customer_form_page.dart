import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:uuid/uuid.dart';

import '../../../core/core.dart';
import '../../../core/ui/ui.dart';
import '../../people/people.dart';
import '../domain/customer.dart';
import 'customer_providers.dart';

/// Add (`customerId == null`) or edit a customer.
class CustomerFormPage extends StatelessWidget {
  const CustomerFormPage({super.key, this.customerId});
  final String? customerId;

  @override
  Widget build(BuildContext context) => PersonPage<Customer>(
    noun: 'customer',
    id: customerId,
    listRoute: '/customers',
    lookup: (ref, id) => ref.watch(customerByIdProvider(id)),
    archive: (ref, id, role) =>
        ref.read(customerRepositoryProvider).archive(id, role),
    formFor: (c) => CustomerForm(initial: c),
  );
}

/// Reusable so the order wizard can add a customer inline.
class CustomerForm extends ConsumerStatefulWidget {
  const CustomerForm({super.key, this.initial, this.onSaved});
  final Customer? initial;

  /// Called after saving. Defaults to leaving the page.
  final ValueChanged<Customer>? onSaved;

  @override
  ConsumerState<CustomerForm> createState() => _CustomerFormState();
}

class _CustomerFormState extends ConsumerState<CustomerForm> with BusyRunner {
  final _form = GlobalKey<FormState>();
  late final _person = PersonFormController(widget.initial);
  late AgeGroup? _ageGroup = widget.initial?.ageGroup;

  @override
  void dispose() {
    _person.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    final repo = ref.read(customerRepositoryProvider);
    final customer = Customer(
      id: widget.initial?.id ?? const Uuid().v4(),
      salutation: _person.salutation!,
      fullName: _person.name.text.trim(),
      phone1: _person.phone1.text.trim(),
      phone2: _person.phone2.text.trim(),
      address: _person.address.text.trim(),
      gender: _person.gender,
      ageGroup: _ageGroup!,
    );
    await runBusy(
      () => savePerson<Customer>(
        context,
        person: customer,
        noun: 'customer',
        listRoute: '/customers',
        findDuplicates: () => repo.findDuplicates(
          fullName: customer.fullName,
          phone: customer.phone1,
          excludeId: customer.id,
        ),
        save: () => repo.save(customer),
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
    noun: 'customer',
    detail: _ageGroup?.label,
    extra: ChoiceTile<AgeGroup>(
      icon: Icons.cake_outlined,
      label: 'Age group',
      values: AgeGroup.values,
      labelOf: (a) => a.label,
      value: _ageGroup,
      onChanged: (v) => setState(() => _ageGroup = v),
    ),
  );
}
