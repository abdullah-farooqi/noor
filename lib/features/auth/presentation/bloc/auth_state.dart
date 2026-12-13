import '../../domain/entities/auth_user.dart';

sealed class AuthState {
  const AuthState();
}

class AuthInitial extends AuthState {}

class AuthLoading extends AuthState {}

class AuthAuthenticated extends AuthState {
  final AuthUser user;
  final bool onboardingComplete;
  const AuthAuthenticated(this.user, this.onboardingComplete);
}

class AuthGuest extends AuthState {
  final AuthUser user;
  final bool onboardingComplete;
  const AuthGuest(this.user, this.onboardingComplete);
}

class AuthUnauthenticated extends AuthState {}

class AuthErrorState extends AuthState {
  final String message;
  final int failedAttempts;
  final DateTime? lockedUntil;

  const AuthErrorState(
    this.message, {
    this.failedAttempts = 0,
    this.lockedUntil,
  });

  bool get isLockedOut =>
      lockedUntil != null && DateTime.now().isBefore(lockedUntil!);

  Duration get remainingLockout {
    if (lockedUntil == null) return Duration.zero;
    final remaining = lockedUntil!.difference(DateTime.now());
    return remaining.isNegative ? Duration.zero : remaining;
  }
}

class AuthPasswordResetSent extends AuthState {
  const AuthPasswordResetSent();
}
