abstract class AuthEvent {
  const AuthEvent();
}

class AuthStarted extends AuthEvent {}

class AuthRetryRequested extends AuthEvent {}

class AuthEmailSignInRequested extends AuthEvent {
  final String email;
  final String password;
  const AuthEmailSignInRequested({required this.email, required this.password});
}

class AuthGoogleSignInRequested extends AuthEvent {}

class AuthEmailSignUpRequested extends AuthEvent {
  final String email;
  final String password;
  const AuthEmailSignUpRequested({required this.email, required this.password});
}

class AuthGuestContinueRequested extends AuthEvent {}

class AuthSignOutRequested extends AuthEvent {}

class AuthPasswordResetRequested extends AuthEvent {
  final String email;
  const AuthPasswordResetRequested({required this.email});
}
