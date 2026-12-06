import 'app_user.dart';

enum AuthStatus { needsSetup, loggedOut, loggedIn }

class AuthState {
  const AuthState._(this.status, [this.user]);
  const AuthState.needsSetup() : this._(AuthStatus.needsSetup);
  const AuthState.loggedOut() : this._(AuthStatus.loggedOut);
  const AuthState.loggedIn(AppUser user) : this._(AuthStatus.loggedIn, user);

  final AuthStatus status;
  final AppUser? user;
}
