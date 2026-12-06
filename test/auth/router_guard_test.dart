import 'package:flutter_test/flutter_test.dart';
import 'package:optical/core/core.dart';
import 'package:optical/core/router.dart';
import 'package:optical/features/auth/auth.dart';

AuthState _in(UserRole role) => AuthState.loggedIn(
  AppUser(id: '1', username: 'u', displayName: 'U', role: role, isActive: true),
);

void main() {
  test('loading state parks on splash', () {
    expect(guardRedirect(null, '/orders'), '/splash');
    expect(guardRedirect(null, '/splash'), isNull);
  });

  test('the splash holds until it is done, whatever the sign-in state', () {
    expect(
      guardRedirect(_in(UserRole.owner), '/orders', splashDone: false),
      '/splash',
    );
    expect(
      guardRedirect(const AuthState.loggedOut(), '/login', splashDone: false),
      '/splash',
    );
    expect(
      guardRedirect(_in(UserRole.owner), '/splash', splashDone: false),
      isNull,
    );
  });

  test('first run goes to setup', () {
    expect(guardRedirect(const AuthState.needsSetup(), '/orders'), '/setup');
    expect(guardRedirect(const AuthState.needsSetup(), '/setup'), isNull);
  });

  test('logged out goes to login', () {
    expect(guardRedirect(const AuthState.loggedOut(), '/customers'), '/login');
    expect(guardRedirect(const AuthState.loggedOut(), '/login'), isNull);
  });

  test('logged in leaves the auth pages', () {
    expect(guardRedirect(_in(UserRole.staff), '/login'), '/orders');
    expect(guardRedirect(_in(UserRole.staff), '/splash'), '/orders');
    expect(guardRedirect(_in(UserRole.staff), '/customers'), isNull);
  });

  test('only the owner reaches /users', () {
    expect(guardRedirect(_in(UserRole.staff), '/users'), '/orders');
    expect(guardRedirect(_in(UserRole.owner), '/users'), isNull);
  });

  test('only the owner reaches /backup', () {
    expect(guardRedirect(_in(UserRole.staff), '/backup'), '/orders');
    expect(guardRedirect(_in(UserRole.owner), '/backup'), isNull);
  });
}
