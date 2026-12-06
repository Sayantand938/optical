import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../features/auth/auth.dart';
import '../features/backup/backup.dart';
import '../features/consultants/consultants.dart';
import '../features/customers/customers.dart';
import '../features/orders/orders.dart';
import '../features/profiles/profiles.dart';
import '../features/settings/settings.dart';
import '../features/shell/shell.dart';
import 'providers.dart';

const _authPaths = {'/splash', '/login', '/setup'};

/// Pure guard logic, kept separate so it can be unit tested.
///
/// Until [splashDone], the app stays on the splash screen whatever the
/// sign-in state.
String? guardRedirect(
  AuthState? auth,
  String location, {
  bool splashDone = true,
}) {
  if (!splashDone) return location == '/splash' ? null : '/splash';
  if (auth == null) return location == '/splash' ? null : '/splash';
  switch (auth.status) {
    case AuthStatus.needsSetup:
      return location == '/setup' ? null : '/setup';
    case AuthStatus.loggedOut:
      return location == '/login' ? null : '/login';
    case AuthStatus.loggedIn:
      if (_authPaths.contains(location)) return '/orders';
      if ((location.startsWith('/users') || location.startsWith('/backup')) &&
          !auth.user!.isOwner) {
        return '/orders';
      }
      return null;
  }
}

final routerProvider = Provider<GoRouter>((ref) {
  final refresh = ValueNotifier<int>(0);
  ref.listen(authControllerProvider, (_, _) => refresh.value++);
  ref.listen(splashDoneProvider, (_, _) => refresh.value++);
  ref.onDispose(refresh.dispose);

  final router = GoRouter(
    initialLocation: '/splash',
    refreshListenable: refresh,
    redirect: (context, state) => guardRedirect(
      ref.read(authControllerProvider).value,
      state.matchedLocation,
      splashDone: ref.read(splashDoneProvider),
    ),
    routes: [
      GoRoute(path: '/splash', builder: (_, _) => const SplashPage()),
      GoRoute(path: '/setup', builder: (_, _) => const SetupPage()),
      GoRoute(path: '/login', builder: (_, _) => const LoginPage()),
      StatefulShellRoute.indexedStack(
        builder: (_, _, shell) => AppShell(navigationShell: shell),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/orders',
                builder: (_, _) => const OrdersPage(),
                routes: [
                  GoRoute(
                    path: 'new',
                    builder: (_, _) => const OrderWizardPage(),
                  ),
                  GoRoute(
                    path: ':id',
                    builder: (_, s) =>
                        OrderDetailPage(orderId: s.pathParameters['id']!),
                    routes: [
                      GoRoute(
                        path: 'prescription',
                        builder: (_, s) =>
                            PrescriptionPage(orderId: s.pathParameters['id']!),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/customers',
                builder: (_, _) => const CustomersPage(),
                routes: [
                  GoRoute(
                    path: 'new',
                    builder: (_, _) => const CustomerFormPage(),
                  ),
                  GoRoute(
                    path: ':id',
                    builder: (_, s) => CustomerProfilePage(
                      customerId: s.pathParameters['id']!,
                    ),
                    routes: [
                      GoRoute(
                        path: 'edit',
                        builder: (_, s) => CustomerFormPage(
                          customerId: s.pathParameters['id'],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/consultants',
                builder: (_, _) => const ConsultantsPage(),
                routes: [
                  GoRoute(
                    path: 'new',
                    builder: (_, _) => const ConsultantFormPage(),
                  ),
                  GoRoute(
                    path: ':id',
                    builder: (_, s) => ConsultantProfilePage(
                      consultantId: s.pathParameters['id']!,
                    ),
                    routes: [
                      GoRoute(
                        path: 'edit',
                        builder: (_, s) => ConsultantFormPage(
                          consultantId: s.pathParameters['id'],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(path: '/users', builder: (_, _) => const UsersPage()),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(path: '/backup', builder: (_, _) => const BackupPage()),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/settings',
                builder: (_, _) => const SettingsPage(),
              ),
            ],
          ),
        ],
      ),
    ],
  );
  ref.onDispose(router.dispose);
  return router;
});
