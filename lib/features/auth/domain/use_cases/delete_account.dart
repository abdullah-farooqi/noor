import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';
import '../../../../core/errors/failures.dart';
import '../repositories/i_auth_repository.dart';

@injectable
class DeleteAccount {
  final IAuthRepository _repository;

  DeleteAccount(this._repository);

  Future<Either<Failure, void>> call() {
    return _repository.deleteAccount();
  }
}
