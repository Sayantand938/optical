import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/core.dart';
import '../../../core/ui/ui.dart';
import '../../auth/auth.dart';
import '../../consultants/consultants.dart';
import '../../customers/customers.dart';
import '../domain/order.dart';

const _stepTitles = [
  'Customer',
  'Consultant',
  'Dates and status',
  'Total and payment',
  'Review',
];

/// Statuses a brand-new order can start in.
const _startStatuses = [
  OrderStatus.ordered,
  OrderStatus.inLab,
  OrderStatus.ready,
];

class OrderWizardPage extends ConsumerStatefulWidget {
  const OrderWizardPage({super.key});

  @override
  ConsumerState<OrderWizardPage> createState() => _OrderWizardPageState();
}

class _OrderWizardPageState extends ConsumerState<OrderWizardPage> {
  final _moneyForm = GlobalKey<FormState>();
  final _total = TextEditingController();
  final _payment = TextEditingController();

  int _step = 0;
  bool _saving = false;

  Customer? _customer;
  Consultant? _consultant;
  DateTime _orderDate = dateOnly(DateTime.now());
  DateTime? _promisedDate;
  OrderStatus _status = OrderStatus.ordered;
  PaymentMethod _method = PaymentMethod.cash;
  DateTime _paymentDate = dateOnly(DateTime.now());
  String? _promisedError;

  /// Shown under the step title. A snackbar would cover the Back/Next bar.
  String? _stepError;

  @override
  void dispose() {
    _total.dispose();
    _payment.dispose();
    super.dispose();
  }

  int? get _totalPaise => parseRupees(_total.text);
  int? get _paymentPaise =>
      _payment.text.trim().isEmpty ? null : parseRupees(_payment.text);

  bool _validateStep() {
    switch (_step) {
      case 0:
        if (_customer == null) {
          setState(() => _stepError = 'Pick or add a customer to continue');
          return false;
        }
        return true;
      case 2:
        final promised = _promisedDate;
        final bad = promised != null && promised.isBefore(_orderDate);
        setState(
          () =>
              _promisedError = bad ? 'Must not be before the order date' : null,
        );
        return !bad;
      case 3:
        return _moneyForm.currentState!.validate();
      default:
        return true;
    }
  }

  void _next() {
    if (_validateStep()) {
      setState(() {
        _step++;
        _stepError = null;
      });
    }
  }

  Future<void> _create() async {
    final user = ref.read(currentUserProvider);
    final paid = _paymentPaise;
    setState(() => _saving = true);
    try {
      final order = await ref
          .read(orderRepositoryProvider)
          .create(
            customerId: _customer!.id,
            consultantId: _consultant?.id,
            orderDate: _orderDate,
            promisedDate: _promisedDate,
            status: _status,
            totalAmount: _totalPaise!,
            firstPayment: paid == null
                ? null
                : PaymentDraft(
                    amount: paid,
                    paidAt: _paymentDate,
                    method: _method,
                  ),
            receivedBy: user.id,
          );
      if (mounted) context.pushReplacement('/orders/${order.id}');
    } catch (e) {
      if (mounted) {
        setState(() {
          _saving = false;
          _stepError = errorText(e);
        });
      }
    }
  }

  Future<T?> _addInline<T>(
    String title,
    Widget Function(ValueChanged<T>) form,
  ) => Navigator.of(context).push<T>(
    MaterialPageRoute(
      fullscreenDialog: true,
      builder: (ctx) => Scaffold(
        appBar: AppBar(title: Text(title)),
        body: ContentWidth(child: form((v) => Navigator.of(ctx).pop(v))),
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final last = _step == _stepTitles.length - 1;
    return Scaffold(
      appBar: AppBar(title: const Text('New order')),
      body: ContentWidth(
        child: Column(
          children: [
            LinearProgressIndicator(value: (_step + 1) / _stepTitles.length),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'Step ${_step + 1} of ${_stepTitles.length} · ${_stepTitles[_step]}',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
            ),
            if (_stepError != null)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    _stepError!,
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.error,
                    ),
                  ),
                ),
              ),
            Expanded(child: _body()),
            const Divider(height: 1),
            Padding(
              padding: const EdgeInsets.all(12),
              child: Row(
                children: [
                  if (_step > 0)
                    OutlinedButton(
                      onPressed: _saving
                          ? null
                          : () => setState(() {
                              _step--;
                              _stepError = null;
                            }),
                      child: const Text('Back'),
                    ),
                  const Spacer(),
                  FilledButton(
                    onPressed: _saving ? null : (last ? _create : _next),
                    child: Text(last ? 'Create order' : 'Next'),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _body() => switch (_step) {
    0 => EntityPicker<Customer>(
      key: const ValueKey('customer-picker'),
      search: (q) => ref.read(customerRepositoryProvider).watchAll(query: q),
      title: (c) => c.displayName,
      subtitle: (c) => c.phone1,
      selected: _customer,
      onChanged: (c) => setState(() {
        _customer = c;
        _stepError = null;
      }),
      onAdd: () => _addInline<Customer>(
        'New customer',
        (done) => CustomerForm(onSaved: done),
      ),
      searchHint: 'Search by name or phone',
      addLabel: 'Add new customer',
      emptyMessage: 'No customers yet. Add one to continue.',
    ),
    1 => EntityPicker<Consultant>(
      key: const ValueKey('consultant-picker'),
      search: (q) => ref.read(consultantRepositoryProvider).watchAll(query: q),
      title: (c) => c.displayName,
      subtitle: (c) => c.role.label,
      selected: _consultant,
      onChanged: (c) => setState(() => _consultant = c),
      onAdd: () => _addInline<Consultant>(
        'New consultant',
        (done) => ConsultantForm(onSaved: done),
      ),
      searchHint: 'Search by name (optional step)',
      addLabel: 'Add new consultant',
      emptyMessage: 'No consultants yet. You can skip this step.',
    ),
    2 => _datesStep(),
    3 => _moneyStep(),
    _ => _reviewStep(),
  };

  Widget _datesStep() => ListView(
    padding: const EdgeInsets.all(16),
    children: [
      DateField(
        label: 'Order date',
        value: _orderDate,
        onChanged: (d) => setState(() => _orderDate = d ?? _orderDate),
      ),
      const SizedBox(height: 16),
      DateField(
        label: 'Promised date (optional)',
        value: _promisedDate,
        allowClear: true,
        errorText: _promisedError,
        onChanged: (d) => setState(() {
          _promisedDate = d;
          _promisedError = null;
        }),
      ),
      const SizedBox(height: 16),
      ChoiceField<OrderStatus>(
        label: 'Status',
        values: _startStatuses,
        labelOf: (s) => s.label,
        value: _status,
        onChanged: (s) => _status = s ?? _status,
      ),
    ],
  );

  Widget _moneyStep() => Form(
    key: _moneyForm,
    child: ListView(
      padding: const EdgeInsets.all(16),
      children: [
        TextFormField(
          controller: _total,
          decoration: const InputDecoration(
            labelText: 'Total amount',
            prefixText: '₹ ',
          ),
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          validator: (v) {
            final p = parseRupees(v);
            return (p == null || p <= 0) ? 'Enter an amount above zero' : null;
          },
        ),
        const SizedBox(height: 24),
        Text(
          'First payment (optional)',
          style: Theme.of(context).textTheme.titleSmall,
        ),
        const SizedBox(height: 8),
        TextFormField(
          controller: _payment,
          decoration: const InputDecoration(
            labelText: 'Amount received',
            prefixText: '₹ ',
          ),
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          validator: (v) {
            if ((v ?? '').trim().isEmpty) return null;
            final p = parseRupees(v);
            if (p == null || p <= 0) return 'Enter an amount above zero';
            final total = _totalPaise;
            if (total != null && p > total) return 'Cannot exceed the total';
            return null;
          },
        ),
        const SizedBox(height: 16),
        ChoiceField<PaymentMethod>(
          label: 'Payment method',
          values: PaymentMethod.values,
          labelOf: (m) => m.label,
          value: _method,
          onChanged: (m) => _method = m ?? _method,
        ),
        const SizedBox(height: 16),
        DateField(
          label: 'Payment date',
          value: _paymentDate,
          onChanged: (d) => setState(() => _paymentDate = d ?? _paymentDate),
        ),
      ],
    ),
  );

  Widget _reviewStep() {
    final total = _totalPaise ?? 0;
    final paid = _paymentPaise ?? 0;
    final rows = <(String, String)>[
      ('Customer', '${_customer!.displayName} · ${_customer!.phone1}'),
      ('Consultant', _consultant == null ? 'None' : _consultant!.displayName),
      ('Order date', formatDate(_orderDate)),
      (
        'Promised date',
        _promisedDate == null ? 'Not set' : formatDate(_promisedDate!),
      ),
      ('Status', _status.label),
      ('Total', formatInr(total)),
      (
        'First payment',
        paid == 0
            ? 'None'
            : '${formatInr(paid)} · ${_method.label} · ${formatDate(_paymentDate)}',
      ),
      ('Balance', formatInr(total - paid)),
    ];
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          child: Column(
            children: [
              for (final (label, value) in rows)
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 10,
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(
                        width: 120,
                        child: Text(
                          label,
                          style: TextStyle(
                            color: Theme.of(context)
                                .colorScheme
                                .onSurfaceVariant,
                          ),
                        ),
                      ),
                      Expanded(child: Text(value, textAlign: TextAlign.end)),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}
