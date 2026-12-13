import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';
import '../../../../core/errors/failures.dart';
import '../entities/auth_user.dart';
import '../repositories/i_auth_repository.dart';

@injectable
class SignInWithEmail {
  final IAuthRepository _repository;

  SignInWithEmail(this._repository);

  Future<Either<Failure, AuthUser>> call(String email, String password) {
    return _repository.signInWithEmail(email, password);
  }
}
