import 'package:dio/dio.dart';
import 'package:taghyeer_task/core/errors/exceptions.dart';
import 'package:taghyeer_task/core/errors/failures.dart';

class AppUtils {
  AppUtils._();

  // Convert DioException to AppException
  static AppException handleDioError(DioException error) {
    switch (error.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return const TimeoutException(
          message: 'Connection timeout. Please try again.',
        );
      case DioExceptionType.badResponse:
        return _handleResponseError(error.response?.statusCode);
      case DioExceptionType.cancel:
        return const AppException(message: 'Request was cancelled');
      case DioExceptionType.connectionError:
        return const NetworkException(
          message: 'No internet connection. Please check your network.',
        );
      case DioExceptionType.badCertificate:
        return const AppException(message: 'SSL certificate error');
      case DioExceptionType.unknown:
        return const AppException(
          message: 'Something went wrong. Please try again.',
        );
    }
  }

  static AppException _handleResponseError(int? statusCode) {
    switch (statusCode) {
      case 400:
        return const AppException(
          message: 'Bad request',
          statusCode: 400,
        );
      case 401:
        return const UnauthorizedException(
          message: 'Session expired. Please login again.',
        );
      case 403:
        return const AppException(
          message: 'Access forbidden',
          statusCode: 403,
        );
      case 404:
        return const NotFoundException(
          message: 'Resource not found',
        );
      case 500:
        return const ServerException(
          message: 'Internal server error',
          statusCode: 500,
        );
      case 502:
        return const ServerException(
          message: 'Bad gateway',
          statusCode: 502,
        );
      case 503:
        return const ServerException(
          message: 'Service unavailable',
          statusCode: 503,
        );
      default:
        return ServerException(
          message: 'Server error occurred',
          statusCode: statusCode,
        );
    }
  }

  // Convert AppException to Failure
  static Failure exceptionToFailure(AppException exception) {
    if (exception is NetworkException) {
      return NetworkFailure(message: exception.message);
    } else if (exception is ServerException) {
      return ServerFailure(
        message: exception.message,
        code: exception.statusCode?.toString(),
      );
    } else if (exception is UnauthorizedException) {
      return UnauthorizedFailure(message: exception.message);
    } else if (exception is NotFoundException) {
      return NotFoundFailure(message: exception.message);
    } else if (exception is TimeoutException) {
      return TimeoutFailure(message: exception.message);
    } else if (exception is CacheException) {
      return CacheFailure(message: exception.message);
    } else if (exception is ValidationException) {
      return ValidationFailure(message: exception.message);
    } else {
      return UnknownFailure(message: exception.message);
    }
  }

  // Truncate text with ellipsis
  static String truncateText(String text, int maxLength) {
    if (text.length <= maxLength) return text;
    return '${text.substring(0, maxLength)}...';
  }

  // Validate email
  static bool isValidEmail(String email) {
    final emailRegex = RegExp(
      r'^[a-zA-Z0-9.]+@[a-zA-Z0-9]+\.[a-zA-Z]+',
    );
    return emailRegex.hasMatch(email);
  }

  // Validate password (minimum 6 characters)
  static bool isValidPassword(String password) {
    return password.length >= 6;
  }

  // Validate username (minimum 3 characters)
  static bool isValidUsername(String username) {
    return username.trim().length >= 3;
  }
}
