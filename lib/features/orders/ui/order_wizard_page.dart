import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/core.dart';
import '../../../core/ui/ui.dart';
import '../../consultants/consultants.dart';
import '../../customers/customers.dart';
import 'order_wizard_controller.dart';
import 'prescription_form.dart';
import 'status_visuals.dart';
import 'wizard_chrome.dart';
import 'wizard_summary.dart';
import 'wizard_tiles.dart';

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

/// Days after the order date offered as quick promised dates.
const _promiseShortcuts = [(3, '3 days'), (7, '1 week'), (14, '2 weeks')];

/// Shares of the total offered as quick first payments.
const _paymentShortcuts = [(25, '25%'), (50, '50%'), (100, 'Full')];

/// The new-order wizard. What has been entered, and every rule about it,
/// lives in [orderWizardProvider]; this page owns the text boxes and draws
/// the steps.
class OrderWizardPage extends ConsumerStatefulWidget {
  const OrderWizardPage({super.key});

  @override
  ConsumerState<OrderWizardPage> createState() => _OrderWizardPageState();
}

class _OrderWizardPageState extends ConsumerState<OrderWizardPage> {
  final _total = TextEditingController();
  final _payment = TextEditingController();
  final _number = TextEditingController();

  OrderWizardController get _wizard => ref.read(orderWizardProvider.notifier);

  @override
  void initState() {
    super.initState();
    unawaited(_wizard.restore());
  }

  @override
  void dispose() {
    _total.dispose();
    _payment.dispose();
    _number.dispose();
    super.dispose();
  }

  /// Keeps a text box in step with the state when the state, not the user,
  /// changed it (a draft came back, a share-of-total button was tapped).
  void _mirror(
    String Function(WizardState) pick,
    TextEditingController controller,
  ) {
    ref.listen(orderWizardProvider.select(pick), (_, text) {
      if (controller.text != text) controller.text = text;
    });
  }

  Future<void> _discard() async {
    final ok = await confirm(
      context,
      title: 'Discard this draft?',
      message: 'Everything entered for this order will be cleared.',
      confirmLabel: 'Discard',
    );
    if (!ok || !mounted) return;
    await _wizard.discard();
  }

  Future<void> _create() async {
    final order = await _wizard.create();
    if (order == null || !mounted) return;
    context.pushReplacement('/orders/${order.id}');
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
    _mirror((s) => s.total, _total);
    _mirror((s) => s.payment, _payment);
    _mirror((s) => s.orderNumber, _number);
    final s = ref.watch(orderWizardProvider);
    final wide = isWideLayout(context);
    final last = s.isLast;

    return Scaffold(
      appBar: AppBar(
        title: const Text('New order'),
        actions: [
          if (s.hasDraft)
            TextButton.icon(
              onPressed: s.saving ? null : _discard,
              icon: const Icon(Icons.delete_outline_rounded),
              label: const Text('Discard draft'),
            ),
          const SizedBox(width: 8),
        ],
      ),
      body: !s.ready
          ? const Center(child: CircularProgressIndicator())
          : Stack(
              children: [
                Positioned.fill(child: wide ? _wideBody(s) : _phoneBody(s)),
                // Floats over the content, which leaves room for it.
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: 0,
                  child: WizardBottomBar(
                    canGoBack: !s.isFirst,
                    last: last,
                    busy: s.saving,
                    maxWidth: wide ? Sizes.desktopMax : Sizes.contentMax,
                    sidePadding: wide ? 32 : 16,
                    onBack: _wizard.back,
                    onNext: last ? _create : _wizard.next,
                  ),
                ),
              ],
            ),
    );
  }

  /// Step title, the "draft restored" note and any error, above the fields.
  Widget _head(WizardState s) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    spacing: 12,
    children: [
      WizardStepHeader(
        step: s.step,
        count: _steps.length,
        title: _steps[s.step].title,
        help: _steps[s.step].help,
      ),
      if (s.restored) _DraftNote(onDismiss: _wizard.dismissRestoredNote),
      if (s.stepError != null) WizardError(s.stepError!),
    ],
  );

  Widget _phoneBody(WizardState s) => ContentWidth(
    child: Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
          child: _head(s),
        ),
        Expanded(child: _body(s, wide: false)),
      ],
    ),
  );

  Widget _wideBody(WizardState s) => ContentWidth(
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
                Align(alignment: Alignment.centerLeft, child: _head(s)),
                const SizedBox(height: 8),
                Expanded(child: _body(s, wide: true)),
              ],
            ),
          ),
          // The review step is the summary, so it needs no second copy.
          if (!s.isLast)
            SizedBox(
              width: Sizes.wizardSummary,
              child: SingleChildScrollView(
                child: WizardSummaryPanel(draft: s.summary),
              ),
            ),
        ],
      ),
    ),
  );

  Widget _body(WizardState s, {required bool wide}) => switch (s.step) {
    0 => EntityPicker<Customer>(
      key: const ValueKey('customer-picker'),
      search: (q) => ref.read(customerRepositoryProvider).watchAll(query: q),
      title: (c) => c.displayName,
      subtitle: (c) => c.phone1,
      selected: s.customer,
      onChanged: _wizard.selectCustomer,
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
      selected: s.consultant,
      onChanged: _wizard.selectConsultant,
      onAdd: () => _addInline<Consultant>(
        'New consultant',
        (done) => ConsultantForm(onSaved: done),
      ),
      searchHint: 'Search by name',
      addLabel: 'Add new consultant',
      emptyMessage: 'No consultants yet. You can skip this step.',
      bottomInset: Sizes.floatingBarClearance,
    ),
    2 => _datesStep(s),
    3 => _prescriptionStep(s),
    4 => _moneyStep(s),
    _ => WizardReview(draft: s.summary, wide: wide),
  };

  Widget _datesStep(WizardState s) => ListView(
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
        hint: '${s.nextNumber}',
        helper: 'Leave blank to use the next number, ${s.nextNumber}.',
        errorText: s.numberError,
        onChanged: () => _wizard.setOrderNumber(_number.text),
      ),
      const SizedBox(height: 20),
      WizardDateTile(
        label: 'Order date',
        value: s.orderDate,
        onChanged: _wizard.setOrderDate,
      ),
      const SizedBox(height: 20),
      WizardDateTile(
        label: 'Promised date',
        icon: Icons.event_available_outlined,
        value: s.promisedDate,
        allowClear: true,
        errorText: s.promisedError,
        onChanged: _wizard.setPromisedDate,
      ),
      const SizedBox(height: 10),
      Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          for (final (days, label) in _promiseShortcuts)
            FilterPill(
              label: label,
              selected: s.promisedDate == s.promiseDate(days),
              onChanged: (_) => _wizard.promiseInDays(days),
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
          for (final status in wizardStartStatuses)
            FilterPill(
              label: status.label,
              selected: s.status == status,
              onChanged: (_) => _wizard.setStatus(status),
            ),
        ],
      ),
    ],
  );

  Widget _prescriptionStep(WizardState s) => ListView(
    padding: const EdgeInsets.fromLTRB(
      16,
      8,
      16,
      24 + Sizes.floatingBarClearance,
    ),
    children: [
      PrescriptionForm(
        key: ValueKey('prescription-${s.epoch}'),
        value: s.prescription,
        onChanged: _wizard.setPrescription,
      ),
    ],
  );

  Widget _moneyStep(WizardState s) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final total = s.totalPaise;
    final hasTotal = total != null && total > 0;
    final hasPayment = s.payment.trim().isNotEmpty;
    final draft = s.summary;

    return ListView(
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
          decoration: InputDecoration(
            labelText: 'Total amount',
            prefixText: '₹ ',
            errorText: s.totalError,
          ),
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          onChanged: _wizard.setTotal,
        ),
        const SizedBox(height: 28),
        const WizardLabel('First payment', hint: 'optional'),
        const SizedBox(height: 12),
        TextFormField(
          controller: _payment,
          decoration: InputDecoration(
            labelText: 'Amount received',
            prefixText: '₹ ',
            errorText: s.paymentError,
          ),
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          onChanged: _wizard.setPayment,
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
                  selected: s.paymentPaise == total * percent ~/ 100,
                  onChanged: (_) => _wizard.payPercent(percent),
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
                  selected: s.method == m,
                  onChanged: (_) => _wizard.setMethod(m),
                ),
            ],
          ),
          const SizedBox(height: 16),
          WizardDateTile(
            label: 'Payment date',
            value: s.paymentDate,
            onChanged: _wizard.setPaymentDate,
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
