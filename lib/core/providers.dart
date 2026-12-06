import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../features/auth/auth.dart';
import '../features/auth/data/drift_user_repository.dart';
import '../features/auth/data/password_hasher.dart';
import '../features/auth/data/session_store.dart';
import '../features/backup/backup.dart';
import '../features/backup/data/drift_backup_service.dart';
import '../features/consultants/consultants.dart';
import '../features/consultants/data/drift_consultant_repository.dart';
import '../features/customers/customers.dart';
import '../features/customers/data/drift_customer_repository.dart';
import '../features/orders/data/drift_order_repository.dart';
import '../features/orders/data/drift_prescription_repository.dart';
import '../features/orders/data/pdf_invoice_renderer.dart';
import '../features/orders/data/prefs_order_draft_store.dart';
import '../features/orders/orders.dart';
import 'database/app_database.dart';
import 'database/database_location.dart';
import 'money.dart';

/// False until the splash screen has been up for its minimum time. The
/// router keeps the app on `/splash` until then, even if sign-in is ready.
final splashDoneProvider = NotifierProvider<SplashDone, bool>(SplashDone.new);

class SplashDone extends Notifier<bool> {
  @override
  bool build() => false;

  void finish() => state = true;
}

/// The current time. Repositories and the screens that show "today" read it
/// instead of `DateTime.now()`, so tests can pin it.
final clockProvider = Provider<DateTime Function()>((ref) => DateTime.now);

/// Today's date (no time of day). Changes at each local midnight, so a screen
/// left open overnight updates its overdue and due labels.
final todayProvider = NotifierProvider<TodayNotifier, DateTime>(
  TodayNotifier.new,
);

class TodayNotifier extends Notifier<DateTime> {
  Timer? _timer;

  @override
  DateTime build() {
    ref.onDispose(() => _timer?.cancel());
    final now = ref.watch(clockProvider)();
    _schedule(now);
    return dateOnly(now);
  }

  void _schedule(DateTime now) {
    final nextMidnight = DateTime(now.year, now.month, now.day + 1);
    _timer = Timer(nextMidnight.difference(now), () {
      final fresh = ref.read(clockProvider)();
      state = dateOnly(fresh);
      _schedule(fresh);
    });
  }
}

final databaseProvider = Provider<AppDatabase>((ref) {
  final db = AppDatabase();
  ref.onDispose(db.close);
  return db;
});

/// Overridden in `main()` once preferences are loaded.
final sharedPreferencesProvider = Provider<SharedPreferences>(
  (ref) => throw UnimplementedError('sharedPreferencesProvider not overridden'),
);

final sessionStoreProvider = Provider<SessionStore>(
  (ref) => PrefsSessionStore(ref.watch(sharedPreferencesProvider)),
);

final passwordHasherProvider = Provider((ref) => const PasswordHasher());

final userRepositoryProvider = Provider<UserRepository>(
  (ref) => DriftUserRepository(
    ref.watch(databaseProvider),
    ref.watch(passwordHasherProvider),
    clock: ref.watch(clockProvider),
  ),
);

final customerRepositoryProvider = Provider<CustomerRepository>(
  (ref) => DriftCustomerRepository(
    ref.watch(databaseProvider),
    clock: ref.watch(clockProvider),
  ),
);

final consultantRepositoryProvider = Provider<ConsultantRepository>(
  (ref) => DriftConsultantRepository(
    ref.watch(databaseProvider),
    clock: ref.watch(clockProvider),
  ),
);

final orderRepositoryProvider = Provider<OrderRepository>(
  (ref) => DriftOrderRepository(
    ref.watch(databaseProvider),
    clock: ref.watch(clockProvider),
  ),
);

final prescriptionRepositoryProvider = Provider<PrescriptionRepository>(
  (ref) => DriftPrescriptionRepository(
    ref.watch(databaseProvider),
    clock: ref.watch(clockProvider),
  ),
);

final invoiceRendererProvider = Provider<InvoiceRenderer>(
  (ref) => PdfInvoiceRenderer(),
);

final orderDraftStoreProvider = Provider<OrderDraftStore>(
  (ref) => PrefsOrderDraftStore(ref.watch(sharedPreferencesProvider)),
);

final backupServiceProvider = Provider<BackupService>(
  (ref) => DriftBackupService(
    ref.watch(databaseProvider),
    databaseFile: databaseFile,
    tempDir: getTemporaryDirectory,
  ),
);
