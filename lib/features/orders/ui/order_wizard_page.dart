import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/core.dart';
import '../../../core/ui/ui.dart';
import '../../auth/auth.dart';
import '../../consultants/consultants.dart';
import '../../customers/customers.dart';
import '../domain/order.dart';
import '../domain/order_draft.dart';
import '../domain/prescription.dart';
import 'order_wizard_widgets.dart';
import 'prescription_form.dart';
import 'status_visuals.dart';

class _Step {
  const _Step(this.title, this.help);
  final String title;
  final String help;
}

const _steps = [
  _Step('Who is it for?', 'Pick a customer, or add a new one.'),
  _Step('Which consultant?', 'Optional. Skip it if it does not matter.'),
  _Step('Dates and status', 'When it was placed, and where it stands today.'),
  _Step('Prescription', 'Optional. Skip it if there is no eye test to record.'),
  _Step(
    'Total and payment',
    'What the order costs and what was paid up front.',
  ),
  _Step('Review', 'Check everything, then create the order.'),
];

/// Statuses a brand-new order can start in.
const _startStatuses = [
  OrderStatus.ordered,
  OrderStatus.inLab,
  OrderStatus.ready,
];

/// Days after the order date offered as quick promised dates.
const _promiseShortcuts = [(3, '3 days'), (7, '1 week'), (14, '2 weeks')];

/// Shares of the total offered as quick first payments.
const _paymentShortcuts = [(25, '25%'), (50, '50%'), (100, 'Full')];

class OrderWizardPage extends ConsumerStatefulWidget {
  const OrderWizardPage({super.key});

  @override
  ConsumerState<OrderWizardPage> createState() => _OrderWizardPageState();
}

class _OrderWizardPageState extends ConsumerState<OrderWizardPage> {
  final _moneyForm = GlobalKey<FormState>();
  final _total = TextEditingController();
  final _payment = TextEditingController();
  final _number = TextEditingController();

  int _step = 0;
  bool _saving = false;

  /// False until a saved draft, if there is one, has been put back.
  bool _ready = false;

  /// A draft from an earlier visit was put back: say so, once.
  bool _restored = false;

  Customer? _customer;
  Consultant? _consultant;
  DateTime _orderDate = dateOnly(DateTime.now());
  DateTime? _promisedDate;
  OrderStatus _status = OrderStatus.ordered;
  PaymentMethod _method = PaymentMethod.cash;
  DateTime _paymentDate = dateOnly(DateTime.now());
  String? _promisedError;
  String? _numberError;

  /// The eye test. Blank means none: it is only saved with something in it.
  Prescription _rx = Prescription.blank(dateOnly(DateTime.now()));

  /// Bumped to rebuild the prescription form's text boxes after a reset.
  int _rxEpoch = 0;

  /// What a blank order id becomes: shown as the field's hint.
  int _nextNumber = 1;

  /// Shown under the step title. A snackbar would cover the Back/Next bar.
  String? _stepError;

  @override
  void initState() {
    super.initState();
    unawaited(_restore());
  }

  @override
  void dispose() {
    _total.dispose();
    _payment.dispose();
    _number.dispose();
    super.dispose();
  }

  // ----- draft -------------------------------------------------------------

  OrderDraft get _draft => OrderDraft(
    step: _step,
    customerId: _customer?.id,
    consultantId: _consultant?.id,
    orderDate: _orderDate,
    promisedDate: _promisedDate,
    status: _status,
    total: _total.text,
    payment: _payment.text,
    orderNumber: _number.text,
    method: _method,
    paymentDate: _paymentDate,
    prescription: _rx,
  );

  /// Writes the form to the draft store after every change, so leaving the
  /// wizard (or closing the app) loses nothing.
  void _save() => unawaited(ref.read(orderDraftStoreProvider).write(_draft));

  /// Runs [change] and keeps the draft up to date.
  void _update(VoidCallback change) {
    setState(change);
    _save();
  }

  Future<void> _restore() async {
    final draft = ref.read(orderDraftStoreProvider).read();
    try {
      _nextNumber = await ref.read(orderRepositoryProvider).nextNumber();
      _number.text = '$_nextNumber';
    } catch (_) {
      // Without a suggestion the field starts blank, which means "the next".
    }
    if (draft != null) {
      try {
        final customer = draft.customerId == null
            ? null
            : await ref
                  .read(customerRepositoryProvider)
                  .getById(draft.customerId!);
        final consultant = draft.consultantId == null
            ? null
            : await ref
                  .read(consultantRepositoryProvider)
                  .getById(draft.consultantId!);
        if (!mounted) return;
        _customer = customer;
        _consultant = consultant;
        _orderDate = draft.orderDate;
        _promisedDate = draft.promisedDate;
        _status = _startStatuses.contains(draft.status)
            ? draft.status
            : OrderStatus.ordered;
        _total.text = draft.total;
        _payment.text = draft.payment;
        if (draft.orderNumber.isNotEmpty) _number.text = draft.orderNumber;
        _method = draft.method;
        _paymentDate = draft.paymentDate;
        _rx = draft.prescription ?? _rx;
        _rxEpoch++;
        // Later steps need a customer; start over from the first without one.
        _step = customer == null ? 0 : draft.step.clamp(0, _steps.length - 1);
        _restored = !draft.isEmpty;
      } catch (_) {
        // An unreadable draft is not worth a crash: start fresh.
      }
    }
    if (mounted) setState(() => _ready = true);
  }

  Future<void> _discard() async {
    final ok = await confirm(
      context,
      title: 'Discard this draft?',
      message: 'Everything entered for this order will be cleared.',
      confirmLabel: 'Discard',
    );
    if (!ok || !mounted) return;
    await ref.read(orderDraftStoreProvider).clear();
    if (!mounted) return;
    setState(() {
      _step = 0;
      _customer = null;
      _consultant = null;
      _orderDate = dateOnly(DateTime.now());
      _promisedDate = null;
      _status = OrderStatus.ordered;
      _method = PaymentMethod.cash;
      _paymentDate = dateOnly(DateTime.now());
      _rx = Prescription.blank(dateOnly(DateTime.now()));
      _rxEpoch++;
      _total.clear();
      _payment.clear();
      _number.text = '$_nextNumber';
      _numberError = null;
      _promisedError = null;
      _stepError = null;
      _restored = false;
    });
  }

  // ----- steps -------------------------------------------------------------

  int? get _totalPaise => parseRupees(_total.text);
  int? get _paymentPaise =>
      _payment.text.trim().isEmpty ? null : parseRupees(_payment.text);

  /// The typed order id; null if blank or not a positive number.
  int? get _numberValue {
    final n = int.tryParse(_number.text.trim());
    return n != null && n > 0 ? n : null;
  }

  WizardDraft get _summary {
    final total = _totalPaise ?? 0;
    return WizardDraft(
      customer: _customer,
      consultant: _consultant,
      orderDate: _orderDate,
      promisedDate: _promisedDate,
      status: _status,
      orderNumber: _numberValue ?? _nextNumber,
      total: total > 0 ? total : 0,
      paid: total > 0 ? (_paymentPaise ?? 0).clamp(0, total) : 0,
      method: _method,
      paymentDate: _paymentDate,
      hasPrescription: !_rx.isEmpty,
      prescriptionBrief: _rx.brief,
    );
  }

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
        final blank = _number.text.trim().isEmpty;
        final badNumber = !blank && _numberValue == null;
        setState(() {
          _promisedError = bad ? 'Must not be before the order date' : null;
          _numberError = badNumber ? 'Enter a number above zero' : null;
        });
        return !bad && !badNumber;
      case 4:
        return _moneyForm.currentState!.validate();
      default:
        return true;
    }
  }

  void _next() {
    if (_validateStep()) {
      _update(() {
        _step++;
        _stepError = null;
      });
    }
  }

  void _back() => _update(() {
    _step--;
    _stepError = null;
  });

  Future<void> _create() async {
    final user = ref.read(currentUserProvider);
    final paid = _paymentPaise;
    setState(() => _saving = true);
    try {
      final order = await ref
          .read(orderRepositoryProvider)
          .create(
            number: _numberValue,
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
            prescription: _rx.isEmpty ? null : _rx,
            receivedBy: user.id,
          );
      // The order exists now; the draft has done its job.
      await ref.read(orderDraftStoreProvider).clear();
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

  // ----- build -------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    final wide = isWideLayout(context);
    final last = _step == _steps.length - 1;
    final hasDraft = !_draft.isEmpty;

    return Scaffold(
      appBar: AppBar(
        title: const Text('New order'),
        actions: [
          if (hasDraft)
            TextButton.icon(
              onPressed: _saving ? null : _discard,
              icon: const Icon(Icons.delete_outline_rounded),
              label: const Text('Discard draft'),
            ),
          const SizedBox(width: 8),
        ],
      ),
      body: !_ready
          ? const Center(child: CircularProgressIndicator())
          : Stack(
              children: [
                Positioned.fill(child: wide ? _wideBody(last) : _phoneBody()),
                // Floats over the content, which leaves room for it.
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: 0,
                  child: WizardBottomBar(
                    canGoBack: _step > 0,
                    last: last,
                    busy: _saving,
                    maxWidth: wide ? Sizes.desktopMax : Sizes.contentMax,
                    sidePadding: wide ? 32 : 16,
                    onBack: _back,
                    onNext: last ? _create : _next,
                  ),
                ),
              ],
            ),
    );
  }

  /// Step title, the "draft restored" note and any error, above the fields.
  Widget _head() => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    spacing: 12,
    children: [
      WizardStepHeader(
        step: _step,
        count: _steps.length,
        title: _steps[_step].title,
        help: _steps[_step].help,
      ),
      if (_restored)
        _DraftNote(onDismiss: () => setState(() => _restored = false)),
      if (_stepError != null) WizardError(_stepError!),
    ],
  );

  Widget _phoneBody() => ContentWidth(
    child: Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
          child: _head(),
        ),
        Expanded(child: _body(wide: false)),
      ],
    ),
  );

  Widget _wideBody(bool last) => ContentWidth(
    maxWidth: Sizes.desktopMax,
    child: Padding(
      padding: const EdgeInsets.fromLTRB(32, 24, 32, 0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 32,
        children: [
          Expanded(
            child: Column(
              children: [
                Align(alignment: Alignment.centerLeft, child: _head()),
                const SizedBox(height: 8),
                Expanded(child: _body(wide: true)),
              ],
            ),
          ),
          // The review step is the summary, so it needs no second copy.
          if (!last)
            SizedBox(
              width: Sizes.wizardSummary,
              child: SingleChildScrollView(
                child: WizardSummaryPanel(draft: _summary),
              ),
            ),
        ],
      ),
    ),
  );

  Widget _body({required bool wide}) => switch (_step) {
    0 => EntityPicker<Customer>(
      key: const ValueKey('customer-picker'),
      search: (q) => ref.read(customerRepositoryProvider).watchAll(query: q),
      title: (c) => c.displayName,
      subtitle: (c) => c.phone1,
      selected: _customer,
      onChanged: (c) => _update(() {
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
      bottomInset: Sizes.floatingBarClearance,
    ),
    1 => EntityPicker<Consultant>(
      key: const ValueKey('consultant-picker'),
      search: (q) => ref.read(consultantRepositoryProvider).watchAll(query: q),
      title: (c) => c.displayName,
      subtitle: (c) => c.role.label,
      selected: _consultant,
      onChanged: (c) => _update(() => _consultant = c),
      onAdd: () => _addInline<Consultant>(
        'New consultant',
        (done) => ConsultantForm(onSaved: done),
      ),
      searchHint: 'Search by name',
      addLabel: 'Add new consultant',
      emptyMessage: 'No consultants yet. You can skip this step.',
      bottomInset: Sizes.floatingBarClearance,
    ),
    2 => _datesStep(),
    3 => _prescriptionStep(),
    4 => _moneyStep(),
    _ => WizardReview(draft: _summary, wide: wide),
  };

  Widget _datesStep() => ListView(
    padding: const EdgeInsets.fromLTRB(
      16,
      8,
      16,
      24 + Sizes.floatingBarClearance,
    ),
    children: [
      WizardNumberTile(
        label: 'Order ID (optional)',
        controller: _number,
        hint: '$_nextNumber',
        helper: 'Leave blank to use the next number, $_nextNumber.',
        errorText: _numberError,
        onChanged: () => _update(() => _numberError = null),
      ),
      const SizedBox(height: 20),
      WizardDateTile(
        label: 'Order date',
        value: _orderDate,
        onChanged: (d) => _update(() => _orderDate = d ?? _orderDate),
      ),
      const SizedBox(height: 20),
      WizardDateTile(
        label: 'Promised date',
        icon: Icons.event_available_outlined,
        value: _promisedDate,
        allowClear: true,
        errorText: _promisedError,
        onChanged: (d) => _update(() {
          _promisedDate = d;
          _promisedError = null;
        }),
      ),
      const SizedBox(height: 10),
      Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          for (final (days, label) in _promiseShortcuts)
            FilterPill(
              label: label,
              selected: _promisedDate == _orderDate.add(Duration(days: days)),
              onChanged: (_) => _update(() {
                _promisedDate = _orderDate.add(Duration(days: days));
                _promisedError = null;
              }),
            ),
        ],
      ),
      const SizedBox(height: 28),
      const WizardLabel('Status', hint: 'where the order stands today'),
      const SizedBox(height: 10),
      Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          for (final s in _startStatuses)
            FilterPill(
              label: s.label,
              selected: _status == s,
              onChanged: (_) => _update(() => _status = s),
            ),
        ],
      ),
    ],
  );

  Widget _prescriptionStep() => ListView(
    padding: const EdgeInsets.fromLTRB(
      16,
      8,
      16,
      24 + Sizes.floatingBarClearance,
    ),
    children: [
      PrescriptionForm(
        key: ValueKey('prescription-$_rxEpoch'),
        value: _rx,
        onChanged: (v) => _update(() => _rx = v),
      ),
    ],
  );

  Widget _moneyStep() {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final total = _totalPaise;
    final hasTotal = total != null && total > 0;
    final hasPayment = _payment.text.trim().isNotEmpty;
    final draft = _summary;

    return Form(
      key: _moneyForm,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(
          16,
          8,
          16,
          24 + Sizes.floatingBarClearance,
        ),
        children: [
          TextFormField(
            controller: _total,
            style: theme.textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.w700,
              fontFeatures: tabularFigures,
            ),
            decoration: const InputDecoration(
              labelText: 'Total amount',
              prefixText: '₹ ',
            ),
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            onChanged: (_) => _update(() {}),
            validator: (v) {
              final p = parseRupees(v);
              return (p == null || p <= 0)
                  ? 'Enter an amount above zero'
                  : null;
            },
          ),
          const SizedBox(height: 28),
          const WizardLabel('First payment', hint: 'optional'),
          const SizedBox(height: 12),
          TextFormField(
            controller: _payment,
            decoration: const InputDecoration(
              labelText: 'Amount received',
              prefixText: '₹ ',
            ),
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            onChanged: (_) => _update(() {}),
            validator: (v) {
              if ((v ?? '').trim().isEmpty) return null;
              final p = parseRupees(v);
              if (p == null || p <= 0) return 'Enter an amount above zero';
              final total = _totalPaise;
              if (total != null && p > total) return 'Cannot exceed the total';
              return null;
            },
          ),
          if (hasTotal) ...[
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final (percent, label) in _paymentShortcuts)
                  FilterPill(
                    label: label,
                    selected: _paymentPaise == total * percent ~/ 100,
                    onChanged: (_) => _update(
                      () =>
                          _payment.text = paiseToInput(total * percent ~/ 100),
                    ),
                  ),
              ],
            ),
          ],
          if (hasPayment) ...[
            const SizedBox(height: 24),
            const WizardLabel('Paid by'),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final m in PaymentMethod.values)
                  FilterPill(
                    label: m.label,
                    icon: paymentMethodIcon(m),
                    selected: _method == m,
                    onChanged: (_) => _update(() => _method = m),
                  ),
              ],
            ),
            const SizedBox(height: 16),
            WizardDateTile(
              label: 'Payment date',
              value: _paymentDate,
              onChanged: (d) => _update(() => _paymentDate = d ?? _paymentDate),
            ),
          ],
          if (hasTotal) ...[
            const SizedBox(height: 28),
            Container(
              padding: const EdgeInsets.all(18),
              decoration: cardDecoration(context),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 10,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          draft.balance <= 0
                              ? 'Fully paid'
                              : 'Balance after this',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                      ),
                      Text(
                        formatInr(draft.balance),
                        style: theme.textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w700,
                          fontFeatures: tabularFigures,
                          color: draft.balance <= 0 ? null : scheme.error,
                        ),
                      ),
                    ],
                  ),
                  PaidBar(fraction: draft.paid / draft.total, height: 8),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Tells the user their earlier, unfinished order is back.
class _DraftNote extends StatelessWidget {
  const _DraftNote({required this.onDismiss});
  final VoidCallback onDismiss;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 4, 4, 4),
      decoration: ShapeDecoration(
        color: scheme.secondaryContainer,
        shape: squircle(Radii.medium),
      ),
      child: Row(
        spacing: 10,
        children: [
          Icon(
            Icons.history_rounded,
            size: 20,
            color: scheme.onSecondaryContainer,
          ),
          Expanded(
            child: Text(
              'Continuing from your saved draft.',
              style: TextStyle(color: scheme.onSecondaryContainer),
            ),
          ),
          IconButton(
            tooltip: 'Dismiss',
            icon: Icon(
              Icons.close_rounded,
              size: 18,
              color: scheme.onSecondaryContainer,
            ),
            onPressed: onDismiss,
          ),
        ],
      ),
    );
  }
}
