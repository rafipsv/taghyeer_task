abstract class Failure {
  final String message;
  final String? code;

  const Failure({
    required this.message,
    this.code,
  });

  @override
  String toString() => 'Failure: $message';
}

class ServerFailure extends Failure {
  const ServerFailure({
    String? message,
    super.code,
  }) : super(
          message: message ?? 'Server error occurred',
        );
}

class NetworkFailure extends Failure {
  const NetworkFailure({
    String? message,
  }) : super(
          message: message ?? 'No internet connection',
          code: 'NETWORK_ERROR',
        );
}

class CacheFailure extends Failure {
  const CacheFailure({
    String? message,
  }) : super(
          message: message ?? 'Cache error occurred',
          code: 'CACHE_ERROR',
        );
}

class UnauthorizedFailure extends Failure {
  const UnauthorizedFailure({
    String? message,
  }) : super(
          message: message ?? 'Unauthorized access',
          code: 'UNAUTHORIZED',
        );
}

class NotFoundFailure extends Failure {
  const NotFoundFailure({
    String? message,
  }) : super(
          message: message ?? 'Resource not found',
          code: 'NOT_FOUND',
        );
}

class TimeoutFailure extends Failure {
  const TimeoutFailure({
    String? message,
  }) : super(
          message: message ?? 'Request timeout',
          code: 'TIMEOUT_ERROR',
        );
}

class ValidationFailure extends Failure {
  const ValidationFailure({
    String? message,
  }) : super(
          message: message ?? 'Validation error',
          code: 'VALIDATION_ERROR',
        );
}

class UnknownFailure extends Failure {
  const UnknownFailure({
    String? message,
  }) : super(
          message: message ?? 'An unknown error occurred',
          code: 'UNKNOWN_ERROR',
        );
}
