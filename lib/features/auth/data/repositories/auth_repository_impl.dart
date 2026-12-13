import 'package:drift/drift.dart';
import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';
import 'package:firebase_auth/firebase_auth.dart' as fb;
import 'package:noor/core/database/app_database.dart';
import 'package:noor/core/errors/failures.dart';
import '../../domain/entities/auth_user.dart';
import '../../domain/repositories/i_auth_repository.dart';
import '../datasources/firebase_auth_datasource.dart';

@LazySingleton(as: IAuthRepository)
class AuthRepositoryImpl implements IAuthRepository {
  final FirebaseAuthDatasource _datasource;
  final AppDatabase _db;

  AuthRepositoryImpl(this._datasource, this._db);

  Failure _handleException(dynamic e) {
    if (e is fb.FirebaseAuthException) {
      switch (e.code) {
        case 'email-already-in-use':
          return const AuthFailure(
            "An account with this email already exists. Sign in instead.",
          );

        // Merge user-not-found, wrong-password, AND invalid-credential
        // into one non-enumerable message. Never tell the attacker which half is wrong.
        case 'user-not-found':
        case 'wrong-password':
        case 'invalid-credential':
        case 'INVALID_LOGIN_CREDENTIALS':
          return const AuthFailure(
            "Email or password is incorrect.",
          );

        case 'invalid-email':
          return const AuthFailure(
            "That doesn't look like a valid email address.",
          );
        case 'too-many-requests':
          return const AuthFailure(
            "Too many attempts. Please wait a moment and try again.",
          );
        case 'network-request-failed':
          return const AuthFailure(
            "No internet connection. Check your connection and try again.",
          );
        case 'requires-recent-login':
          return const AuthFailure(
            "For your security, sign out, sign in again, then delete the account.",
          );
        case 'weak-password':
          return const AuthFailure(
            "Password must be at least 8 characters.",
          );
        case 'user-disabled':
          return const AuthFailure(
            "This account has been disabled. Contact support.",
          );
        case 'sign-in-cancelled':
          return const AuthFailure("Google Sign-In was cancelled.");
        case 'google-sign-in-failed':
          return AuthFailure(e.message ?? 'Google Sign-In failed.');
        default:
          // Never surface the raw Firebase message — it may contain internal details
          return const AuthFailure("Authentication failed. Please try again.");
      }
    }
    return const AuthFailure("Something went wrong. Please try again.");
  }

  Failure _handleDatabaseException(dynamic e) {
    return CacheFailure('Failed to load local data: $e');
  }

  Future<void> _updateLocalSettings({
    String? firebaseUid,
    String? email,
    String? displayName,
    required bool isGuest,
  }) async {
    final query = _db.select(_db.settings)..where((s) => s.id.equals(1));
    var row = await query.getSingleOrNull();

    // A different account must not see the previous person's history. There is
    // no cloud copy, so this is permanent.
    if (!isGuest && row?.firebaseUid != null && row!.firebaseUid != firebaseUid) {
      await _db.transaction(() async {
        await _db.delete(_db.prayers).go();
        await _db.delete(_db.qazaQueue).go();
        await _db.delete(_db.prayerTimes).go();
        await _db.delete(_db.settings).go();
      });
      row = null;
    }

    final isSameAuthenticatedUser =
        row != null && !isGuest && row.firebaseUid == firebaseUid;
    final isSameGuestSession = row != null && isGuest && row.isGuest;
    final isGuestUpgrade = row != null && !isGuest && row.isGuest;
    // Sign-out resets the flag, so a returning user is recognised by the
    // prayer-time signature, which is only written once setup reached times.
    final onboardingComplete = switch (row) {
      null => false,
      _ when isSameGuestSession || isGuestUpgrade => row.onboardingComplete,
      _ when isSameAuthenticatedUser =>
        row.onboardingComplete || row.prayerTimesCacheSignature != null,
      _ => false,
    };

    final companion = SettingsCompanion(
      id: const Value(1),
      firebaseUid: isGuest ? const Value.absent() : Value(firebaseUid),
      email: Value(email),
      displayName: displayName != null
          ? Value(displayName)
          : const Value.absent(),
      name: displayName != null ? Value(displayName) : const Value.absent(),
      isGuest: Value(isGuest),
      onboardingComplete: Value(onboardingComplete),
      createdAt: row == null ? Value(DateTime.now()) : Value(row.createdAt),
    );

    await _db.into(_db.settings).insertOnConflictUpdate(companion);
  }

  @override
  Future<Either<Failure, AuthUser>> signInWithEmail(
    String email,
    String password,
  ) async {
    try {
      final normalizedEmail = email.trim().toLowerCase();
      final credentials =
          await _datasource.signInWithEmail(normalizedEmail, password);
      final user = credentials.user!;
      await _updateLocalSettings(
        firebaseUid: user.uid,
        email: user.email,
        displayName: user.displayName,
        isGuest: false,
      );
      return Right(AuthUser(uid: user.uid, email: user.email, isGuest: false));
    } catch (e) {
      return Left(_handleException(e));
    }
  }

  @override
  Future<Either<Failure, AuthUser>> signUpWithEmail(
    String email,
    String password,
  ) async {
    try {
      final normalizedEmail = email.trim().toLowerCase();
      final credentials =
          await _datasource.signUpWithEmail(normalizedEmail, password);
      final user = credentials.user!;
      await _updateLocalSettings(
        firebaseUid: user.uid,
        email: user.email,
        displayName: user.displayName,
        isGuest: false,
      );
      return Right(AuthUser(uid: user.uid, email: user.email, isGuest: false));
    } catch (e) {
      return Left(_handleException(e));
    }
  }

  @override
  Future<Either<Failure, AuthUser>> signInWithGoogle() async {
    try {
      final credentials = await _datasource.signInWithGoogle();
      final user = credentials.user!;
      await _updateLocalSettings(
        firebaseUid: user.uid,
        email: user.email,
        displayName: user.displayName,
        isGuest: false,
      );
      return Right(AuthUser(uid: user.uid, email: user.email, isGuest: false));
    } catch (e) {
      return Left(_handleException(e));
    }
  }

  @override
  Future<Either<Failure, void>> signOut() async {
    try {
      await _datasource.signOut();
      // The uid stays so the same user is recognised when they sign back in.
      await (_db.update(_db.settings)..where((s) => s.id.equals(1))).write(
        const SettingsCompanion(
          email: Value(null),
          displayName: Value(null),
          isGuest: Value(false),
          onboardingComplete: Value(false),
        ),
      );
      return const Right(null);
    } catch (e) {
      return Left(_handleException(e));
    }
  }

  /// Removes only the Firebase account; the caller wipes the local data.
  @override
  Future<Either<Failure, void>> deleteAccount() async {
    try {
      await _datasource.deleteAccount();
      return const Right(null);
    } catch (e) {
      return Left(_handleException(e));
    }
  }

  @override
  Future<Either<Failure, AuthUser>> continueAsGuest() async {
    try {
      await _updateLocalSettings(firebaseUid: null, email: null, isGuest: true);
      return const Right(AuthUser(uid: 'guest', email: null, isGuest: true));
    } catch (e) {
      return Left(_handleDatabaseException(e));
    }
  }

  @override
  Stream<Either<Failure, AuthUser?>> watchAuthState() {
    return _datasource.authStateChanges.asyncMap((user) async {
      try {
        if (user == null) {
          final query = _db.select(_db.settings)..where((s) => s.id.equals(1));
          final row = await query.getSingleOrNull();
          if (row != null && row.isGuest) {
            return const Right(
              AuthUser(uid: 'guest', email: null, isGuest: true),
            );
          }
          return const Right(null);
        } else {
          return Right(
            AuthUser(uid: user.uid, email: user.email, isGuest: false),
          );
        }
      } catch (e) {
        return Left(_handleDatabaseException(e));
      }
    });
  }

  @override
  Future<Either<Failure, void>> resetPassword(String email) async {
    try {
      final normalizedEmail = email.trim().toLowerCase();
      await _datasource.sendPasswordResetEmail(normalizedEmail);
      return const Right(null);
    } catch (e) {
      // Do not reveal whether an account exists.
      if (e is fb.FirebaseAuthException && e.code == 'user-not-found') {
        return const Right(null);
      }
      return Left(_handleException(e));
    }
  }
}
