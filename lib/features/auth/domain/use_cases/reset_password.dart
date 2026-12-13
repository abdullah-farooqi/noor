import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';
import '../../../../core/errors/failures.dart';
import '../repositories/i_auth_repository.dart';

@injectable
class ResetPassword {
  final IAuthRepository _repository;

  ResetPassword(this._repository);

  Future<Either<Failure, void>> call(String email) {
    return _repository.resetPassword(email);
  }
}
