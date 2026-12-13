import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';
import '../../../../core/errors/failures.dart';
import '../../../settings/domain/repositories/settings_repository.dart';
import '../../domain/entities/auth_user.dart';
import '../../domain/use_cases/continue_as_guest.dart';
import '../../domain/use_cases/reset_password.dart';
import '../../domain/use_cases/sign_in_with_email.dart';
import '../../domain/use_cases/sign_in_with_google.dart';
import '../../domain/use_cases/sign_out.dart';
import '../../domain/use_cases/sign_up_with_email.dart';
import '../../domain/use_cases/watch_auth_state.dart';
import 'auth_event.dart';
import 'auth_state.dart';

export 'auth_event.dart';
export 'auth_state.dart';

class _AuthChanged extends AuthEvent {
  final Either<Failure, AuthUser?> result;
  const _AuthChanged(this.result);
}

@injectable
class AuthBloc extends Bloc<AuthEvent, AuthState> {
  final WatchAuthState _watchAuthState;
  final SignInWithEmail _signInWithEmail;
  final SignUpWithEmail _signUpWithEmail;
  final SignInWithGoogle _signInWithGoogle;
  final ContinueAsGuest _continueAsGuest;
  final SignOut _signOut;
  final ResetPassword _resetPassword;
  final SettingsRepository _settingsRepository;

  StreamSubscription? _authSubscription;

  // Rate limiting constants
  static const int maxAttempts = 5;
  static const int _maxAttempts = maxAttempts;
  static const Duration _lockoutDuration = Duration(minutes: 5);

  // Track attempts in the bloc
  int _failedAttempts = 0;
  DateTime? _lockedUntil;

  AuthBloc(
    this._watchAuthState,
    this._signInWithEmail,
    this._signUpWithEmail,
    this._signInWithGoogle,
    this._continueAsGuest,
    this._signOut,
    this._resetPassword,
    this._settingsRepository,
  ) : super(AuthInitial()) {
    on<AuthStarted>(_onAuthStarted);
    on<AuthRetryRequested>(
      (event, emit) => _onAuthStarted(AuthStarted(), emit),
    );
    on<_AuthChanged>(_onAuthChanged);
    on<AuthEmailSignInRequested>(_onEmailSignIn);
    on<AuthEmailSignUpRequested>(_onEmailSignUp);
    on<AuthGoogleSignInRequested>(_onGoogleSignIn);
    on<AuthGuestContinueRequested>(_onGuestContinue);
    on<AuthSignOutRequested>(_onSignOut);
    on<AuthPasswordResetRequested>(_onPasswordReset);
  }

  bool _isLockedOut() {
    if (_lockedUntil == null) return false;
    if (DateTime.now().isBefore(_lockedUntil!)) return true;
    // Lockout expired — reset
    _lockedUntil = null;
    _failedAttempts = 0;
    return false;
  }

  Future<void> _onAuthStarted(
    AuthStarted event,
    Emitter<AuthState> emit,
  ) async {
    emit(AuthLoading());
    await _authSubscription?.cancel();
    _authSubscription = _watchAuthState().listen((result) {
      add(_AuthChanged(result));
    });
  }

  Future<bool?> _resolveOnboardingComplete(Emitter<AuthState> emit) async {
    final settingsResult = await _settingsRepository.getSettings();
    return settingsResult.fold((failure) {
      emit(AuthErrorState(failure.message));
      return null;
    }, (settings) => settings.onboardingComplete);
  }

  Future<void> _onAuthChanged(
    _AuthChanged event,
    Emitter<AuthState> emit,
  ) async {
    await event.result.fold(
      (failure) async {
        emit(AuthErrorState(failure.message));
      },
      (user) async {
        if (user == null) {
          emit(AuthUnauthenticated());
        } else {
          final onboardingComplete = await _resolveOnboardingComplete(emit);
          if (onboardingComplete == null) return;
          if (user.isGuest) {
            emit(AuthGuest(user, onboardingComplete));
          } else {
            emit(AuthAuthenticated(user, onboardingComplete));
          }
        }
      },
    );
  }

  Future<void> _onEmailSignIn(
    AuthEmailSignInRequested event,
    Emitter<AuthState> emit,
  ) async {
    if (_isLockedOut()) {
      final remaining = _lockedUntil!.difference(DateTime.now());
      final minutes = remaining.inMinutes + 1;
      emit(
        AuthErrorState(
          'Too many failed attempts. Try again in $minutes minute${minutes == 1 ? '' : 's'}.',
          failedAttempts: _failedAttempts,
          lockedUntil: _lockedUntil,
        ),
      );
      return;
    }

    emit(AuthLoading());
    final result = await _signInWithEmail(event.email, event.password);
    await result.fold(
      (failure) async {
        _failedAttempts++;
        if (_failedAttempts >= _maxAttempts) {
          _lockedUntil = DateTime.now().add(_lockoutDuration);
        }
        emit(
          AuthErrorState(
            failure.message,
            failedAttempts: _failedAttempts,
            lockedUntil: _lockedUntil,
          ),
        );
      },
      (user) async {
        _failedAttempts = 0; // Reset on success
        _lockedUntil = null;
        final onboardingComplete = await _resolveOnboardingComplete(emit);
        if (onboardingComplete == null) return;
        emit(AuthAuthenticated(user, onboardingComplete));
      },
    );
  }

  Future<void> _onEmailSignUp(
    AuthEmailSignUpRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(AuthLoading());
    final result = await _signUpWithEmail(event.email, event.password);
    await result.fold(
      (failure) async => emit(AuthErrorState(failure.message)),
      (user) async {
        final onboardingComplete = await _resolveOnboardingComplete(emit);
        if (onboardingComplete == null) return;
        emit(AuthAuthenticated(user, onboardingComplete));
      },
    );
  }

  Future<void> _onGoogleSignIn(
    AuthGoogleSignInRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(AuthLoading());
    final result = await _signInWithGoogle();
    await result.fold(
      (failure) async => emit(AuthErrorState(failure.message)),
      (user) async {
        final onboardingComplete = await _resolveOnboardingComplete(emit);
        if (onboardingComplete == null) return;
        emit(AuthAuthenticated(user, onboardingComplete));
      },
    );
  }

  Future<void> _onGuestContinue(
    AuthGuestContinueRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(AuthLoading());
    final result = await _continueAsGuest();
    await result.fold(
      (failure) async => emit(AuthErrorState(failure.message)),
      (user) async {
        final onboardingComplete = await _resolveOnboardingComplete(emit);
        if (onboardingComplete == null) return;
        emit(AuthGuest(user, onboardingComplete));
      },
    );
  }

  Future<void> _onSignOut(
    AuthSignOutRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(AuthLoading());
    final result = await _signOut();
    result.fold(
      (failure) => emit(AuthErrorState(failure.message)),
      (_) => emit(AuthUnauthenticated()),
    );
  }

  Future<void> _onPasswordReset(
    AuthPasswordResetRequested event,
    Emitter<AuthState> emit,
  ) async {
    final result = await _resetPassword(event.email);
    result.fold(
      (failure) => emit(AuthErrorState(failure.message)),
      (_) => emit(const AuthPasswordResetSent()),
    );
  }

  @override
  Future<void> close() {
    _authSubscription?.cancel();
    return super.close();
  }
}
