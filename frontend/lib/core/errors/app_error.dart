import 'dart:io';
import 'package:dio/dio.dart';

/// Base class for all app errors
abstract class AppError implements Exception {
  final String message;
  final String? code;
  final dynamic originalError;
  final StackTrace? stackTrace;

  AppError({
    required this.message,
    this.code,
    this.originalError,
    this.stackTrace,
  });

  @override
  String toString() => message;

  /// User-friendly message for display
  String get userMessage => message;

  /// Whether this error should be logged
  bool get shouldLog => true;

  /// Whether this error should be reported to error tracking service
  bool get shouldReport => true;
}

/// Network-related errors
class NetworkError extends AppError {
  NetworkError({
    required super.message,
    super.code,
    super.originalError,
    super.stackTrace,
  });

  factory NetworkError.noConnection() {
    return NetworkError(
      message: 'No internet connection. Please check your network settings.',
      code: 'NO_CONNECTION',
    );
  }

  factory NetworkError.timeout() {
    return NetworkError(
      message: 'Request timed out. Please try again.',
      code: 'TIMEOUT',
    );
  }

  factory NetworkError.serverError({int? statusCode}) {
    return NetworkError(
      message: 'Server error occurred. Please try again later.',
      code: 'SERVER_ERROR_$statusCode',
    );
  }

  factory NetworkError.badRequest(String message) {
    return NetworkError(
      message: message,
      code: 'BAD_REQUEST',
    );
  }

  factory NetworkError.fromDioError(DioException error) {
    switch (error.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return NetworkError.timeout();

      case DioExceptionType.connectionError:
        return NetworkError.noConnection();

      case DioExceptionType.badResponse:
        final statusCode = error.response?.statusCode;
        if (statusCode == 400) {
          final message = error.response?.data['message'] ?? 'Bad request';
          return NetworkError.badRequest(message);
        } else if (statusCode == 401 || statusCode == 403) {
          // Return as NetworkError but with auth-related message
          return NetworkError(
            message: statusCode == 401
                ? 'Session expired. Please login again.'
                : 'You don\'t have permission to perform this action.',
            code: statusCode == 401 ? 'UNAUTHORIZED' : 'FORBIDDEN',
            originalError: error,
          );
        } else if (statusCode == 404) {
          return NetworkError(
            message: 'Resource not found',
            code: 'NOT_FOUND',
            originalError: error,
          );
        } else if (statusCode != null && statusCode >= 500) {
          return NetworkError.serverError(statusCode: statusCode);
        }
        return NetworkError(
          message: error.response?.data['message'] ?? 'Network error occurred',
          code: 'HTTP_$statusCode',
          originalError: error,
        );

      case DioExceptionType.cancel:
        return NetworkError(
          message: 'Request was cancelled',
          code: 'CANCELLED',
          originalError: error,
        );

      case DioExceptionType.unknown:
        if (error.error is SocketException) {
          return NetworkError.noConnection();
        }
        return NetworkError(
          message: 'An unexpected error occurred',
          code: 'UNKNOWN',
          originalError: error,
        );

      default:
        return NetworkError(
          message: 'Network error occurred',
          code: 'NETWORK_ERROR',
          originalError: error,
        );
    }
  }
}

/// Authentication and authorization errors
class AuthError extends AppError {
  AuthError({
    required super.message,
    super.code,
    super.originalError,
    super.stackTrace,
  });

  factory AuthError.unauthorized() {
    return AuthError(
      message: 'Session expired. Please login again.',
      code: 'UNAUTHORIZED',
    );
  }

  factory AuthError.forbidden() {
    return AuthError(
      message: 'You don\'t have permission to perform this action.',
      code: 'FORBIDDEN',
    );
  }

  factory AuthError.invalidCredentials() {
    return AuthError(
      message: 'Invalid email or password.',
      code: 'INVALID_CREDENTIALS',
    );
  }

  factory AuthError.tokenExpired() {
    return AuthError(
      message: 'Your session has expired. Please login again.',
      code: 'TOKEN_EXPIRED',
    );
  }
}

/// Validation errors
class ValidationError extends AppError {
  final Map<String, List<String>>? fieldErrors;

  ValidationError({
    required super.message,
    super.code,
    this.fieldErrors,
    super.originalError,
    super.stackTrace,
  });

  @override
  bool get shouldReport => false; // Don't report validation errors

  String? getFieldError(String field) {
    if (fieldErrors == null || !fieldErrors!.containsKey(field)) {
      return null;
    }
    return fieldErrors![field]!.first;
  }
}

/// Database/Storage errors
class StorageError extends AppError {
  StorageError({
    required super.message,
    super.code,
    super.originalError,
    super.stackTrace,
  });

  factory StorageError.notFound(String entity) {
    return StorageError(
      message: '$entity not found',
      code: 'NOT_FOUND',
    );
  }

  factory StorageError.saveFailed(String entity) {
    return StorageError(
      message: 'Failed to save $entity',
      code: 'SAVE_FAILED',
    );
  }

  factory StorageError.deleteFailed(String entity) {
    return StorageError(
      message: 'Failed to delete $entity',
      code: 'DELETE_FAILED',
    );
  }
}

/// Business logic errors
class BusinessError extends AppError {
  BusinessError({
    required super.message,
    super.code,
    super.originalError,
    super.stackTrace,
  });

  @override
  bool get shouldReport => false; // Business errors are expected
}

/// Location/GPS errors
class LocationError extends AppError {
  LocationError({
    required super.message,
    super.code,
    super.originalError,
    super.stackTrace,
  });

  factory LocationError.permissionDenied() {
    return LocationError(
      message:
          'Location permission denied. Please enable location access in settings.',
      code: 'PERMISSION_DENIED',
    );
  }

  factory LocationError.serviceDisabled() {
    return LocationError(
      message: 'Location service is disabled. Please enable GPS.',
      code: 'SERVICE_DISABLED',
    );
  }

  factory LocationError.timeout() {
    return LocationError(
      message: 'Failed to get location. Please try again.',
      code: 'TIMEOUT',
    );
  }

  factory LocationError.outOfGeofence() {
    return LocationError(
      message: 'You are outside the allowed area.',
      code: 'OUT_OF_GEOFENCE',
    );
  }
}

/// Unknown/unexpected errors
class UnknownError extends AppError {
  UnknownError({
    super.message = 'An unexpected error occurred',
    super.code = 'UNKNOWN',
    super.originalError,
    super.stackTrace,
  });

  factory UnknownError.fromError(dynamic error, StackTrace? stackTrace) {
    return UnknownError(
      message: error.toString(),
      originalError: error,
      stackTrace: stackTrace,
    );
  }
}
