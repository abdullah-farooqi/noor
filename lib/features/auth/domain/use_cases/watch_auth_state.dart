import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';
import '../../../../core/errors/failures.dart';
import '../entities/auth_user.dart';
import '../repositories/i_auth_repository.dart';

@injectable
class WatchAuthState {
  final IAuthRepository _repository;

  WatchAuthState(this._repository);

  Stream<Either<Failure, AuthUser?>> call() {
    return _repository.watchAuthState();
  }
}
