/// Base failure type returned by repositories (Clean Architecture boundary).
abstract class Failure {
  final String message;
  const Failure(this.message);
}

class ServerFailure extends Failure {
  const ServerFailure(super.message);
}

class AuthFailure extends Failure {
  const AuthFailure(super.message);
}

class CacheFailure extends Failure {
  const CacheFailure(super.message);
}

class NetworkFailure extends Failure {
  const NetworkFailure(super.message);
}

class ValidationFailure extends Failure {
  const ValidationFailure(super.message);
}

/// A lightweight Either-style result used across the domain layer so
/// use cases never throw across architectural boundaries.
class Result<T> {
  final T? data;
  final Failure? failure;

  const Result.success(this.data) : failure = null;
  const Result.failed(this.failure) : data = null;

  bool get isSuccess => failure == null;
  bool get isFailure => failure != null;
}
