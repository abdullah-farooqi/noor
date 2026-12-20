abstract class Failure {
  final String message;
  const Failure(this.message);

  @override
  String toString() => message;
}

class CacheFailure extends Failure {
  const CacheFailure([super.message = 'Local database error occurred.']);
}

class NetworkFailure extends Failure {
  const NetworkFailure([
    super.message = 'No internet connection. Please check your network.',
  ]);
}

class ServerFailure extends Failure {
  const ServerFailure([
    super.message = 'Server error occurred. Please try again later.',
  ]);
}

class PermissionFailure extends Failure {
  const PermissionFailure([super.message = 'Required permission was denied.']);
}

class AuthFailure extends Failure {
  const AuthFailure([super.message = 'Authentication error occurred.']);
}

class ValidationFailure extends Failure {
  const ValidationFailure([super.message = 'That is not allowed.']);
}
