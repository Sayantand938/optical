import 'package:flutter/foundation.dart';

import '../core/core.dart';
import '../core/database/database.dart';
import '../features/auth/auth.dart';
import '../features/consultants/consultants.dart';
import '../features/customers/customers.dart';
import '../features/orders/orders.dart';

/// Development convenience: known logins and sample shop data so the app can
/// be tried on screen without going through first-run setup.
///
/// Only runs in debug builds (`kDebugMode`), and can be switched off with
/// `--dart-define=SEED_DEV=false`. Remove before real use.
const seedDevAccounts = bool.fromEnvironment('SEED_DEV', defaultValue: true);

/// Creates the dev Owner and Staff accounts if the database has no Owner yet.
/// Returns true if it seeded anything. A no-op outside debug builds.
Future<bool> seedDevAccountsIfEmpty(UserRepository users) async {
  if (!kDebugMode || !seedDevAccounts) return false;
  if (await users.hasOwner()) return false;
  await users.createUser(
    actingRole: UserRole.owner,
    username: DevConfig.ownerUsername,
    displayName: 'Dev Owner',
    password: DevConfig.ownerPassword,
    role: UserRole.owner,
  );
  await users.createUser(
    actingRole: UserRole.owner,
    username: DevConfig.staffUsername,
    displayName: 'Dev Staff',
    password: DevConfig.staffPassword,
    role: UserRole.staff,
  );
  return true;
}

// ---------------------------------------------------------------------------
// Sample shop data
// ---------------------------------------------------------------------------

typedef _Cust = (
  Salutation,
  String name,
  Gender,
  AgeGroup,
  String phone,
  String? phone2,
  String? address,
);

const _customers = <_Cust>[
  (
    Salutation.mrs,
    'Anita Sharma',
    Gender.female,
    AgeGroup.middleAged,
    '9831012001',
    '9831012002',
    '14 Lake Road, Kolkata',
  ),
  (
    Salutation.mr,
    'Rahul Verma',
    Gender.male,
    AgeGroup.adult,
    '9831012003',
    null,
    null,
  ),
  (
    Salutation.ms,
    'Priya Nair',
    Gender.female,
    AgeGroup.adult,
    '9831012004',
    null,
    '22 Park Street, Kolkata',
  ),
  (
    Salutation.master,
    'Aarav Gupta',
    Gender.male,
    AgeGroup.child,
    '9831012005',
    '9831012006',
    null,
  ),
  (
    Salutation.mr,
    'Suresh Menon',
    Gender.male,
    AgeGroup.senior,
    '9831012007',
    null,
    '7 Gariahat Road, Kolkata',
  ),
  (
    Salutation.mrs,
    'Lakshmi Iyer',
    Gender.female,
    AgeGroup.senior,
    '9831012008',
    null,
    null,
  ),
  (
    Salutation.mr,
    'Imran Khan',
    Gender.male,
    AgeGroup.adult,
    '9831012009',
    null,
    null,
  ),
  (
    Salutation.ms,
    'Sneha Kulkarni',
    Gender.female,
    AgeGroup.adult,
    '9831012010',
    '9831012011',
    null,
  ),
  (
    Salutation.mr,
    'Vikram Singh',
    Gender.male,
    AgeGroup.middleAged,
    '9831012012',
    null,
    '3 Salt Lake, Sector V, Kolkata',
  ),
  (
    Salutation.dr,
    'Neha Bansal',
    Gender.female,
    AgeGroup.adult,
    '9831012013',
    null,
    null,
  ),
  (
    Salutation.miss,
    'Diya Chatterjee',
    Gender.female,
    AgeGroup.teen,
    '9831012014',
    '9831012015',
    null,
  ),
  (
    Salutation.mr,
    'Mohan Das',
    Gender.male,
    AgeGroup.senior,
    '9831012016',
    null,
    '90 Shyambazar, Kolkata',
  ),
];

const _consultants = <(Salutation, String, ConsultantRole, String)>[
  (Salutation.dr, 'Meera Iyer', ConsultantRole.ophthalmologist, '9830000001'),
  (Salutation.mr, 'Arun Nair', ConsultantRole.optometrist, '9830000002'),
  (Salutation.ms, 'Kavita Rao', ConsultantRole.optometrist, '9830000003'),
];

/// customer index, consultant index (or null), days ago, promised after
/// (days, or null), total ₹, paid ₹, final status.
typedef _Order = (int, int?, int, int?, int, int, OrderStatus);

const _orders = <_Order>[
  (0, 0, 118, 7, 8500, 8500, OrderStatus.delivered),
  (1, 1, 110, 5, 3200, 3200, OrderStatus.delivered),
  (2, 2, 104, 7, 12400, 12400, OrderStatus.delivered),
  (3, 1, 98, 6, 5600, 5600, OrderStatus.delivered),
  (4, 0, 92, 10, 18900, 18900, OrderStatus.delivered),
  (5, 0, 85, 10, 9800, 9800, OrderStatus.delivered),
  (6, 2, 80, 4, 2400, 2400, OrderStatus.delivered),
  (0, 0, 74, 7, 6900, 5000, OrderStatus.delivered),
  (7, 1, 70, 6, 7300, 7300, OrderStatus.delivered),
  (8, 0, 66, 8, 15200, 15200, OrderStatus.delivered),
  (9, 2, 60, 5, 4100, 0, OrderStatus.cancelled),
  (1, 1, 55, 5, 6400, 6400, OrderStatus.delivered),
  (10, 1, 50, 6, 3800, 3800, OrderStatus.delivered),
  (11, 0, 46, 9, 11700, 11700, OrderStatus.delivered),
  (2, 2, 41, 7, 5200, 5200, OrderStatus.delivered),
  (3, 1, 37, 6, 4400, 4400, OrderStatus.delivered),
  (4, null, 33, 5, 2900, 2900, OrderStatus.delivered),
  (6, 2, 29, 7, 9100, 3000, OrderStatus.cancelled),
  (7, 1, 26, 6, 8200, 8200, OrderStatus.delivered),
  (5, 0, 22, 10, 13600, 13600, OrderStatus.ready),
  (8, 0, 19, 8, 17400, 10000, OrderStatus.ready),
  (0, 2, 16, 7, 7800, 4000, OrderStatus.inLab),
  (9, 1, 14, 6, 5900, 5900, OrderStatus.ready),
  (10, 1, 12, 5, 3600, 1000, OrderStatus.inLab),
  (1, 2, 10, 4, 2800, 0, OrderStatus.inLab),
  (11, 0, 8, 12, 21500, 10000, OrderStatus.inLab),
  (2, 1, 6, 7, 6200, 2000, OrderStatus.ordered),
  (4, 0, 5, 9, 12800, 5000, OrderStatus.ordered),
  (3, 2, 3, 6, 4700, 0, OrderStatus.ordered),
  (7, 1, 2, null, 8900, 3000, OrderStatus.ordered),
  (6, 2, 1, 7, 3300, 3300, OrderStatus.ordered),
  (8, null, 0, 8, 10500, 2500, OrderStatus.ordered),
];

/// Adds sample customers, consultants and orders (about 30, spread over the
/// last four months, in every status, some overdue or part-paid) so the
/// lists, profiles and order pages have something to show. Safe to call on
/// every start: it does nothing once the first sample customer exists, when
/// there is no Owner to receive the payments, or outside debug builds.
/// Returns true if it added data.
Future<bool> seedDevDataIfEmpty({
  required UserRepository users,
  required CustomerRepository customers,
  required ConsultantRepository consultants,
  required OrderRepository orders,
  DateTime? now,
}) async {
  if (!kDebugMode || !seedDevAccounts) return false;
  final owner = (await users.watchAll().first)
      .where((u) => u.role == UserRole.owner && u.isActive)
      .firstOrNull;
  if (owner == null) return false;
  final first = _customers.first;
  if ((await customers.findDuplicates(
    fullName: first.$2,
    phone: first.$5,
  )).isNotEmpty) {
    return false;
  }

  final today = dateOnly(now ?? DateTime.now());
  final customerIds = <String>[];
  for (final c in _customers) {
    final id = newId();
    customerIds.add(id);
    await customers.save(
      Customer(
        id: id,
        salutation: c.$1,
        fullName: c.$2,
        gender: c.$3,
        ageGroup: c.$4,
        phone1: c.$5,
        phone2: c.$6,
        address: c.$7,
      ),
    );
  }
  final consultantIds = <String>[];
  for (final c in _consultants) {
    final id = newId();
    consultantIds.add(id);
    await consultants.save(
      Consultant(
        id: id,
        salutation: c.$1,
        fullName: c.$2,
        role: c.$3,
        phone1: c.$4,
      ),
    );
  }

  const methods = PaymentMethod.values;
  const rupees = 100; // paise per rupee
  for (var i = 0; i < _orders.length; i++) {
    final (cust, cons, daysAgo, promised, total, paid, status) = _orders[i];
    final date = today.subtract(Duration(days: daysAgo));
    final order = await orders.create(
      customerId: customerIds[cust],
      consultantId: cons == null ? null : consultantIds[cons],
      orderDate: date,
      promisedDate: promised == null
          ? null
          : date.add(Duration(days: promised)),
      status: OrderStatus.ordered,
      totalAmount: total * rupees,
      // Every other order has an eye test, so the page has both kinds.
      prescription: i.isEven ? _samplePrescription(i, date) : null,
      receivedBy: owner.id,
    );
    if (paid > 0) {
      // Every third part-paid order was paid in two instalments.
      final parts = i % 3 == 0 && paid >= 2000 ? 2 : 1;
      for (var p = 0; p < parts; p++) {
        await orders.addPayment(
          order.id,
          PaymentDraft(
            amount:
                (p == parts - 1 ? paid - (paid ~/ parts) * p : paid ~/ parts) *
                rupees,
            paidAt: date.add(Duration(days: p * 2)).isAfter(today)
                ? today
                : date.add(Duration(days: p * 2)),
            method: methods[(i + p) % methods.length],
          ),
          owner.id,
        );
      }
    }
    for (final step in switch (status) {
      OrderStatus.ordered => const <OrderStatus>[],
      OrderStatus.inLab => const [OrderStatus.inLab],
      OrderStatus.ready => const [OrderStatus.inLab, OrderStatus.ready],
      OrderStatus.delivered => const [
        OrderStatus.inLab,
        OrderStatus.ready,
        OrderStatus.delivered,
      ],
      OrderStatus.cancelled => const [OrderStatus.cancelled],
    }) {
      await orders.changeStatus(order.id, step, UserRole.owner);
    }
    if (status == OrderStatus.delivered) {
      final at = date.add(Duration(days: (promised ?? 5)));
      await orders.setDeliveredAt(
        order.id,
        at.isAfter(today) ? today : at,
        UserRole.owner,
      );
    }
  }
  return true;
}

/// A plausible eye test, varied by [i] so the samples are not all alike. The
/// near row only appears on every third one (an addition is for reading).
Prescription _samplePrescription(int i, DateTime date) {
  int power(int n) => ((n % 17) - 8) * 25;
  final reading = i % 3 == 0;
  return Prescription(
    date: date,
    right: EyePrescription(
      sph: power(i * 3),
      cyl: -25 * (i % 4),
      axis: 10 + (i * 17) % 170,
      va: distanceAcuities[i % 4],
      addition: reading ? 100 + 50 * (i % 4) : null,
      nearVa: reading ? nearAcuities[i % 3] : null,
    ),
    left: EyePrescription(
      sph: power(i * 3 + 1),
      cyl: -25 * ((i + 1) % 4),
      axis: 10 + (i * 29) % 170,
      va: distanceAcuities[(i + 1) % 4],
      addition: reading ? 100 + 50 * (i % 4) : null,
    ),
    pdRight: 310 + 5 * (i % 3),
    pdLeft: 315 + 5 * (i % 2),
    medicine: i % 4 == 0 ? 'Lubricant eye drops, 1 drop 4 times a day' : '',
  );
}
