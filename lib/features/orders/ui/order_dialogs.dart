import 'package:material_ui/material_ui.dart';

import '../../../core/core.dart';
import '../../../core/ui/ui.dart';
import '../domain/order.dart';

/// Add or edit a payment. [maxAmount] is the most the ledger can still take.
Future<PaymentDraft?> showPaymentDialog(
  BuildContext context, {
  required int maxAmount,
  Payment? initial,
}) => showDialog<PaymentDraft>(
  context: context,
  builder: (_) => _PaymentDialog(maxAmount: maxAmount, initial: initial),
);

class _PaymentDialog extends StatefulWidget {
  const _PaymentDialog({required this.maxAmount, this.initial});
  final int maxAmount;
  final Payment? initial;

  @override
  State<_PaymentDialog> createState() => _PaymentDialogState();
}

class _PaymentDialogState extends State<_PaymentDialog> {
  final _form = GlobalKey<FormState>();
  late final _amount = TextEditingController(
    text: widget.initial == null ? '' : paiseToInput(widget.initial!.amount),
  );
  late PaymentMethod _method = widget.initial?.method ?? PaymentMethod.cash;
  late DateTime _date = widget.initial?.paidAt ?? dateOnly(DateTime.now());

  @override
  void dispose() {
    _amount.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: Text(widget.initial == null ? 'Record payment' : 'Edit payment'),
    content: SizedBox(
      width: 360,
      child: Form(
        key: _form,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            spacing: 16,
            children: [
              TextFormField(
                controller: _amount,
                autofocus: true,
                decoration: InputDecoration(
                  labelText: 'Amount',
                  prefixText: '₹ ',
                  helperText: 'Up to ${formatInr(widget.maxAmount)}',
                ),
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                validator: (v) {
                  final p = parseRupees(v);
                  if (p == null || p <= 0) return 'Enter an amount above zero';
                  if (p > widget.maxAmount) {
                    return 'Cannot exceed ${formatInr(widget.maxAmount)}';
                  }
                  return null;
                },
              ),
              ChoiceField<PaymentMethod>(
                label: 'Method',
                values: PaymentMethod.values,
                labelOf: (m) => m.label,
                value: _method,
                onChanged: (m) => _method = m ?? _method,
              ),
              DateField(
                label: 'Date',
                value: _date,
                onChanged: (d) => setState(() => _date = d ?? _date),
              ),
            ],
          ),
        ),
      ),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: const Text('Cancel'),
      ),
      FilledButton(
        onPressed: () {
          if (!_form.currentState!.validate()) return;
          Navigator.pop(
            context,
            PaymentDraft(
              amount: parseRupees(_amount.text)!,
              paidAt: _date,
              method: _method,
            ),
          );
        },
        child: const Text('Save'),
      ),
    ],
  );
}

typedef OrderEdit = ({DateTime orderDate, DateTime? promisedDate, int total});

/// Edit order date, promised date and total. [paid] is the floor for the total.
Future<OrderEdit?> showEditOrderDialog(
  BuildContext context, {
  required Order order,
  required int paid,
}) => showDialog<OrderEdit>(
  context: context,
  builder: (_) => _EditOrderDialog(order: order, paid: paid),
);

class _EditOrderDialog extends StatefulWidget {
  const _EditOrderDialog({required this.order, required this.paid});
  final Order order;
  final int paid;

  @override
  State<_EditOrderDialog> createState() => _EditOrderDialogState();
}

class _EditOrderDialogState extends State<_EditOrderDialog> {
  final _form = GlobalKey<FormState>();
  late final _total = TextEditingController(
    text: paiseToInput(widget.order.totalAmount),
  );
  late DateTime _orderDate = widget.order.orderDate;
  late DateTime? _promised = widget.order.promisedDate;
  String? _promisedError;

  @override
  void dispose() {
    _total.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: const Text('Edit order'),
    content: SizedBox(
      width: 360,
      child: Form(
        key: _form,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            spacing: 16,
            children: [
              DateField(
                label: 'Order date',
                value: _orderDate,
                onChanged: (d) => setState(() => _orderDate = d ?? _orderDate),
              ),
              DateField(
                label: 'Promised date',
                value: _promised,
                allowClear: true,
                errorText: _promisedError,
                onChanged: (d) => setState(() {
                  _promised = d;
                  _promisedError = null;
                }),
              ),
              TextFormField(
                controller: _total,
                decoration: InputDecoration(
                  labelText: 'Total amount',
                  prefixText: '₹ ',
                  helperText: widget.paid > 0
                      ? 'At least ${formatInr(widget.paid)} (already paid)'
                      : null,
                ),
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                validator: (v) {
                  final p = parseRupees(v);
                  if (p == null) return 'Enter a valid amount';
                  final e = _totalError(p);
                  return e;
                },
              ),
            ],
          ),
        ),
      ),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: const Text('Cancel'),
      ),
      FilledButton(
        onPressed: () {
          final promised = _promised;
          final bad = promised != null && promised.isBefore(_orderDate);
          setState(
            () => _promisedError = bad
                ? 'Must not be before the order date'
                : null,
          );
          if (bad || !_form.currentState!.validate()) return;
          Navigator.pop(context, (
            orderDate: _orderDate,
            promisedDate: _promised,
            total: parseRupees(_total.text)!,
          ));
        },
        child: const Text('Save'),
      ),
    ],
  );

  String? _totalError(int total) {
    if (total <= 0) return 'Total must be more than zero';
    if (total < widget.paid) return 'Cannot be less than the payments received';
    return null;
  }
}
