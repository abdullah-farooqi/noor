import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';
import '../../../../core/errors/failures.dart';
import '../entities/auth_user.dart';
import '../repositories/i_auth_repository.dart';

@injectable
class SignInWithGoogle {
  final IAuthRepository _repository;

  SignInWithGoogle(this._repository);

  Future<Either<Failure, AuthUser>> call() {
    return _repository.signInWithGoogle();
  }
}
