class AppException implements Exception {
  final String message;
  final int? statusCode;
  final String? errorCode;

  const AppException({
    required this.message,
    this.statusCode,
    this.errorCode,
  });

  @override
  String toString() => 'AppException: $message';
}

class ServerException extends AppException {
  const ServerException({
    String? message,
    super.statusCode,
  }) : super(
          message: message ?? 'Server error occurred',
        );
}

class NetworkException extends AppException {
  const NetworkException({
    String? message,
  }) : super(
          message: message ?? 'No internet connection',
          errorCode: 'NETWORK_ERROR',
        );
}

class CacheException extends AppException {
  const CacheException({
    String? message,
  }) : super(
          message: message ?? 'Cache error occurred',
          errorCode: 'CACHE_ERROR',
        );
}

class UnauthorizedException extends AppException {
  const UnauthorizedException({
    String? message,
  }) : super(
          message: message ?? 'Unauthorized access',
          statusCode: 401,
          errorCode: 'UNAUTHORIZED',
        );
}

class NotFoundException extends AppException {
  const NotFoundException({
    String? message,
  }) : super(
          message: message ?? 'Resource not found',
          statusCode: 404,
          errorCode: 'NOT_FOUND',
        );
}

class TimeoutException extends AppException {
  const TimeoutException({
    String? message,
  }) : super(
          message: message ?? 'Request timeout',
          errorCode: 'TIMEOUT_ERROR',
        );
}

class ValidationException extends AppException {
  const ValidationException({
    String? message,
  }) : super(
          message: message ?? 'Validation error',
          errorCode: 'VALIDATION_ERROR',
        );
}
