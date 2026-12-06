import 'dart:async';
import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/core.dart';
import '../../../core/ui/ui.dart';
import '../../auth/auth.dart';
import '../../consultants/consultants.dart';
import '../../customers/customers.dart';
import '../domain/order.dart';
import '../domain/order_draft.dart';
import '../domain/prescription.dart';
import 'wizard_summary.dart';

/// How many steps the wizard has; the last one is the review.
const wizardStepCount = 6;

/// Statuses a brand-new order can start in.
const wizardStartStatuses = [
  OrderStatus.ordered,
  OrderStatus.inLab,
  OrderStatus.ready,
];

/// The wizard's state, as plain values. The text boxes hold the same
/// strings ([total], [payment], [orderNumber]); the page copies them in
/// whenever [epoch] changes (a draft was restored or discarded).
class WizardState {
  const WizardState({
    required this.orderDate,
    required this.paymentDate,
    required this.prescription,
    this.step = 0,
    this.customer,
    this.consultant,
    this.promisedDate,
    this.status = OrderStatus.ordered,
    this.method = PaymentMethod.cash,
    this.total = '',
    this.payment = '',
    this.orderNumber = '',
    this.nextNumber = 1,
    this.ready = false,
    this.restored = false,
    this.saving = false,
    this.epoch = 0,
    this.stepError,
    this.promisedError,
    this.numberError,
    this.totalError,
    this.paymentError,
  });

  /// A brand-new wizard dated [today].
  factory WizardState.fresh(DateTime today) => WizardState(
    orderDate: today,
    paymentDate: today,
    prescription: Prescription.blank(today),
  );

  final int step;
  final Customer? customer;
  final Consultant? consultant;
  final DateTime orderDate;
  final DateTime? promisedDate;
  final OrderStatus status;
  final PaymentMethod method;
  final DateTime paymentDate;

  /// The eye test. Blank means none: it is only saved with something in it.
  final Prescription prescription;

  /// The amount fields and the order id, as typed.
  final String total;
  final String payment;
  final String orderNumber;

  /// What a blank order id becomes: shown as the field's hint.
  final int nextNumber;

  /// False until a saved draft, if there is one, has been put back.
  final bool ready;

  /// A draft from an earlier visit was put back: say so, once.
  final bool restored;
  final bool saving;

  /// Bumped when the page must reload its text boxes and the prescription
  /// form from the state (restore, discard).
  final int epoch;

  /// Shown under the step title. A snackbar would cover the Back/Next bar.
  final String? stepError;
  final String? promisedError;
  final String? numberError;
  final String? totalError;
  final String? paymentError;

  bool get isFirst => step == 0;
  bool get isLast => step == wizardStepCount - 1;

  /// The total in paise; null if blank or not an amount.
  int? get totalPaise => parseRupees(total);

  /// The first payment in paise; null if blank or not an amount.
  int? get paymentPaise => payment.trim().isEmpty ? null : parseRupees(payment);

  /// The typed order id; null if blank or not a positive number.
  int? get numberValue {
    final n = int.tryParse(orderNumber.trim());
    return n != null && n > 0 ? n : null;
  }

  /// What is worth keeping if the wizard is left now.
  OrderDraft get draft => OrderDraft(
    step: step,
    customerId: customer?.id,
    consultantId: consultant?.id,
    orderDate: orderDate,
    promisedDate: promisedDate,
    status: status,
    total: total,
    payment: payment,
    orderNumber: orderNumber,
    method: method,
    paymentDate: paymentDate,
    prescription: prescription,
  );

  bool get hasDraft => !draft.isEmpty;

  /// The date [days] after the order date, as a quick promised date.
  DateTime promiseDate(int days) =>
      DateTime(orderDate.year, orderDate.month, orderDate.day + days);

  /// What the summary panel and the review step show.
  WizardDraft get summary {
    final amount = totalPaise ?? 0;
    return WizardDraft(
      customer: customer,
      consultant: consultant,
      orderDate: orderDate,
      promisedDate: promisedDate,
      status: status,
      orderNumber: numberValue ?? nextNumber,
      total: amount > 0 ? amount : 0,
      paid: amount > 0 ? (paymentPaise ?? 0).clamp(0, amount) : 0,
      method: method,
      paymentDate: paymentDate,
      hasPrescription: !prescription.isEmpty,
      prescriptionBrief: prescription.brief,
    );
  }

  /// Why the total is not acceptable, or null.
  String? get totalProblem {
    final p = totalPaise;
    return p == null || p <= 0 ? 'Enter an amount above zero' : null;
  }

  /// Why the first payment is not acceptable, or null. Blank is fine.
  String? get paymentProblem {
    if (payment.trim().isEmpty) return null;
    final p = paymentPaise;
    if (p == null || p <= 0) return 'Enter an amount above zero';
    final all = totalPaise;
    if (all != null && p > all) return 'Cannot exceed the total';
    return null;
  }

  /// Why the promised date is not acceptable, or null.
  String? get promisedProblem {
    final promised = promisedDate;
    return promised != null && promised.isBefore(orderDate)
        ? 'Must not be before the order date'
        : null;
  }

  /// Why the typed order id is not acceptable, or null. Blank is fine.
  String? get numberProblem =>
      orderNumber.trim().isNotEmpty && numberValue == null
      ? 'Enter a number above zero'
      : null;

  WizardState copyWith({
    int? step,
    Object? customer = _keep,
    Object? consultant = _keep,
    DateTime? orderDate,
    Object? promisedDate = _keep,
    OrderStatus? status,
    PaymentMethod? method,
    DateTime? paymentDate,
    Prescription? prescription,
    String? total,
    String? payment,
    String? orderNumber,
    int? nextNumber,
    bool? ready,
    bool? restored,
    bool? saving,
    int? epoch,
    Object? stepError = _keep,
    Object? promisedError = _keep,
    Object? numberError = _keep,
    Object? totalError = _keep,
    Object? paymentError = _keep,
  }) => WizardState(
    step: step ?? this.step,
    customer: identical(customer, _keep)
        ? this.customer
        : customer as Customer?,
    consultant: identical(consultant, _keep)
        ? this.consultant
        : consultant as Consultant?,
    orderDate: orderDate ?? this.orderDate,
    promisedDate: identical(promisedDate, _keep)
        ? this.promisedDate
        : promisedDate as DateTime?,
    status: status ?? this.status,
    method: method ?? this.method,
    paymentDate: paymentDate ?? this.paymentDate,
    prescription: prescription ?? this.prescription,
    total: total ?? this.total,
    payment: payment ?? this.payment,
    orderNumber: orderNumber ?? this.orderNumber,
    nextNumber: nextNumber ?? this.nextNumber,
    ready: ready ?? this.ready,
    restored: restored ?? this.restored,
    saving: saving ?? this.saving,
    epoch: epoch ?? this.epoch,
    stepError: identical(stepError, _keep)
        ? this.stepError
        : stepError as String?,
    promisedError: identical(promisedError, _keep)
        ? this.promisedError
        : promisedError as String?,
    numberError: identical(numberError, _keep)
        ? this.numberError
        : numberError as String?,
    totalError: identical(totalError, _keep)
        ? this.totalError
        : totalError as String?,
    paymentError: identical(paymentError, _keep)
        ? this.paymentError
        : paymentError as String?,
  );
}

const Object _keep = Object();

/// The new-order wizard's logic: what has been entered, what is wrong with
/// it, the draft kept in step with it, and creating the order. The page only
/// draws it.
///
/// Every change to what was entered is written to the [OrderDraftStore]
/// (see [build]), so leaving the wizard, or closing the app, loses nothing.
final orderWizardProvider =
    NotifierProvider.autoDispose<OrderWizardController, WizardState>(
      OrderWizardController.new,
    );

class OrderWizardController extends Notifier<WizardState> {
  /// The draft as last handed to the store, to skip writes that change
  /// nothing (an error appearing, the saving flag).
  String? _written;

  /// The order exists; the draft has done its job and must not come back.
  bool _finished = false;

  @override
  WizardState build() {
    listenSelf((_, next) => _saveDraft(next));
    return WizardState.fresh(ref.read(todayProvider));
  }

  void _saveDraft(WizardState next) {
    if (!next.ready || _finished) return;
    final draft = next.draft;
    final json = jsonEncode(draft.toJson());
    if (json == _written) return;
    _written = json;
    unawaited(ref.read(orderDraftStoreProvider).write(draft));
  }

  // ----- restore and discard -----------------------------------------------

  /// Fetches the suggested order id and puts back a saved draft, if there is
  /// one. Call once, when the page opens.
  Future<void> restore() async {
    final draft = ref.read(orderDraftStoreProvider).read();
    var next = state;
    try {
      final number = await ref.read(orderRepositoryProvider).nextNumber();
      next = next.copyWith(nextNumber: number, orderNumber: '$number');
    } catch (_) {
      // Without a suggestion the field starts blank, which means "the next".
    }
    if (draft != null) {
      try {
        final customerId = draft.customerId;
        final consultantId = draft.consultantId;
        final customer = customerId == null
            ? null
            : await ref.read(customerRepositoryProvider).getById(customerId);
        final consultant = consultantId == null
            ? null
            : await ref
                  .read(consultantRepositoryProvider)
                  .getById(consultantId);
        if (!ref.mounted) return;
        next = next.copyWith(
          customer: customer,
          consultant: consultant,
          orderDate: draft.orderDate,
          promisedDate: draft.promisedDate,
          status: wizardStartStatuses.contains(draft.status)
              ? draft.status
              : OrderStatus.ordered,
          total: draft.total,
          payment: draft.payment,
          orderNumber: draft.orderNumber.isNotEmpty ? draft.orderNumber : null,
          method: draft.method,
          paymentDate: draft.paymentDate,
          prescription: draft.prescription,
          // Later steps need a customer; start over from the first without one.
          step: customer == null ? 0 : draft.step.clamp(0, wizardStepCount - 1),
          restored: !draft.isEmpty,
        );
      } catch (_) {
        // An unreadable draft is not worth a crash: start fresh.
      }
    }
    if (!ref.mounted) return;
    // What is restored is already stored; do not write it back.
    _written = jsonEncode(next.draft.toJson());
    state = next.copyWith(ready: true, epoch: state.epoch + 1);
  }

  /// Clears the saved draft and starts again from the first step.
  Future<void> discard() async {
    await ref.read(orderDraftStoreProvider).clear();
    if (!ref.mounted) return;
    _written = null;
    state = WizardState.fresh(ref.read(todayProvider)).copyWith(
      ready: true,
      nextNumber: state.nextNumber,
      orderNumber: '${state.nextNumber}',
      epoch: state.epoch + 1,
    );
  }

  /// Hides the "continuing from your saved draft" note.
  void dismissRestoredNote() => state = state.copyWith(restored: false);

  // ----- entering things ---------------------------------------------------

  void selectCustomer(Customer? customer) =>
      state = state.copyWith(customer: customer, stepError: null);

  void selectConsultant(Consultant? consultant) =>
      state = state.copyWith(consultant: consultant);

  void setOrderNumber(String text) =>
      state = state.copyWith(orderNumber: text, numberError: null);

  /// A null [date] (cleared) keeps the current one: the order always has one.
  void setOrderDate(DateTime? date) =>
      state = state.copyWith(orderDate: date == null ? null : dateOnly(date));

  void setPromisedDate(DateTime? date) => state = state.copyWith(
    promisedDate: date == null ? null : dateOnly(date),
    promisedError: null,
  );

  /// The promised date [days] after the order date.
  void promiseInDays(int days) => setPromisedDate(state.promiseDate(days));

  void setStatus(OrderStatus status) => state = state.copyWith(status: status);

  void setTotal(String text) =>
      state = state.copyWith(total: text, totalError: null, paymentError: null);

  void setPayment(String text) =>
      state = state.copyWith(payment: text, paymentError: null);

  /// Fills the first payment with [percent] of the total.
  void payPercent(int percent) {
    final total = state.totalPaise;
    if (total == null) return;
    setPayment(paiseToInput(total * percent ~/ 100));
  }

  void setMethod(PaymentMethod method) =>
      state = state.copyWith(method: method);

  /// A null [date] keeps the current one.
  void setPaymentDate(DateTime? date) =>
      state = state.copyWith(paymentDate: date == null ? null : dateOnly(date));

  void setPrescription(Prescription prescription) =>
      state = state.copyWith(prescription: prescription);

  // ----- moving between steps ----------------------------------------------

  /// Checks the step being left; true if it may be left. Sets the inline
  /// errors of the step if not.
  bool _validate() {
    switch (state.step) {
      case 0:
        if (state.customer != null) return true;
        state = state.copyWith(stepError: 'Pick or add a customer to continue');
        return false;
      case 2:
        final promised = state.promisedProblem;
        final number = state.numberProblem;
        state = state.copyWith(promisedError: promised, numberError: number);
        return promised == null && number == null;
      case 4:
        final total = state.totalProblem;
        final payment = state.paymentProblem;
        state = state.copyWith(totalError: total, paymentError: payment);
        return total == null && payment == null;
      default:
        return true;
    }
  }

  /// Goes to the next step if the current one is valid.
  void next() {
    if (state.isLast || !_validate()) return;
    state = state.copyWith(step: state.step + 1, stepError: null);
  }

  void back() {
    if (state.isFirst) return;
    state = state.copyWith(step: state.step - 1, stepError: null);
  }

  // ----- creating ----------------------------------------------------------

  /// Creates the order and drops the draft. Returns it, or null if it could
  /// not be created, in which case [WizardState.stepError] says why. On
  /// success [WizardState.saving] stays true: the page is about to leave.
  Future<Order?> create() async {
    final s = state;
    final customer = s.customer;
    final total = s.totalPaise;
    if (customer == null) {
      state = s.copyWith(stepError: 'Pick or add a customer to continue');
      return null;
    }
    if (total == null || total <= 0) {
      state = s.copyWith(stepError: 'Enter a total above zero');
      return null;
    }
    final user = ref.read(currentUserProvider);
    final paid = s.paymentPaise;
    state = s.copyWith(saving: true, stepError: null);
    try {
      final order = await ref
          .read(orderRepositoryProvider)
          .create(
            number: s.numberValue,
            customerId: customer.id,
            consultantId: s.consultant?.id,
            orderDate: s.orderDate,
            promisedDate: s.promisedDate,
            status: s.status,
            totalAmount: total,
            firstPayment: paid == null
                ? null
                : PaymentDraft(
                    amount: paid,
                    paidAt: s.paymentDate,
                    method: s.method,
                  ),
            prescription: s.prescription.isEmpty ? null : s.prescription,
            receivedBy: user.id,
          );
      // The order exists now; the draft has done its job.
      _finished = true;
      await ref.read(orderDraftStoreProvider).clear();
      return order;
    } catch (e) {
      if (ref.mounted) {
        state = state.copyWith(saving: false, stepError: errorText(e));
      }
      return null;
    }
  }
}
