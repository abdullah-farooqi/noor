import 'package:fpdart/fpdart.dart';
import '../../../../core/errors/failures.dart';
import '../entities/auth_user.dart';

abstract class IAuthRepository {
  Future<Either<Failure, AuthUser>> signInWithEmail(
    String email,
    String password,
  );
  Future<Either<Failure, AuthUser>> signUpWithEmail(
    String email,
    String password,
  );
  Future<Either<Failure, AuthUser>> signInWithGoogle();
  Future<Either<Failure, void>> signOut();
  Future<Either<Failure, void>> deleteAccount();
  Future<Either<Failure, AuthUser>> continueAsGuest();
  Stream<Either<Failure, AuthUser?>> watchAuthState();
  Future<Either<Failure, void>> resetPassword(String email);
}
