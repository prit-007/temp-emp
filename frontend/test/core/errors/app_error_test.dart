import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:dio/dio.dart';
import 'package:emp_manage_system/core/errors/app_error.dart';

void main() {
  group('NetworkError', () {
    test('creates with custom message', () {
      final error = NetworkError(message: 'Connection failed');

      expect(error.message, 'Connection failed');
      expect(error.shouldLog, isTrue);
      expect(error.shouldReport, isTrue);
    });

    test('noConnection factory creates correct message', () {
      final error = NetworkError.noConnection();

      expect(error.message,
          'No internet connection. Please check your network settings.');
      expect(error.code, 'NO_CONNECTION');
    });

    test('timeout factory creates correct message', () {
      final error = NetworkError.timeout();

      expect(error.message, 'Request timed out. Please try again.');
      expect(error.code, 'TIMEOUT');
    });

    test('serverError factory creates correct message', () {
      final error = NetworkError.serverError(statusCode: 500);

      expect(error.message, 'Server error occurred. Please try again later.');
      expect(error.code, 'SERVER_ERROR_500');
    });

    test('badRequest factory creates correct message', () {
      final error = NetworkError.badRequest('Invalid input');

      expect(error.message, 'Invalid input');
      expect(error.code, 'BAD_REQUEST');
    });

    test('fromDioError handles connection timeout', () {
      final dioException = DioException(
        requestOptions: RequestOptions(path: '/test'),
        type: DioExceptionType.connectionTimeout,
      );

      final error = NetworkError.fromDioError(dioException);

      expect(error, isA<NetworkError>());
      expect(error.code, 'TIMEOUT');
    });

    test('fromDioError handles send timeout', () {
      final dioException = DioException(
        requestOptions: RequestOptions(path: '/test'),
        type: DioExceptionType.sendTimeout,
      );

      final error = NetworkError.fromDioError(dioException);

      expect(error, isA<NetworkError>());
      expect(error.code, 'TIMEOUT');
    });

    test('fromDioError handles receive timeout', () {
      final dioException = DioException(
        requestOptions: RequestOptions(path: '/test'),
        type: DioExceptionType.receiveTimeout,
      );

      final error = NetworkError.fromDioError(dioException);

      expect(error, isA<NetworkError>());
      expect(error.code, 'TIMEOUT');
    });

    test('fromDioError handles connection error', () {
      final dioException = DioException(
        requestOptions: RequestOptions(path: '/test'),
        type: DioExceptionType.connectionError,
      );

      final error = NetworkError.fromDioError(dioException);

      expect(error, isA<NetworkError>());
      expect(error.code, 'NO_CONNECTION');
    });

    test('fromDioError handles 400 bad request', () {
      final dioException = DioException(
        requestOptions: RequestOptions(path: '/test'),
        type: DioExceptionType.badResponse,
        response: Response(
          requestOptions: RequestOptions(path: '/test'),
          statusCode: 400,
          data: {'message': 'Invalid input'},
        ),
      );

      final error = NetworkError.fromDioError(dioException);

      expect(error, isA<NetworkError>());
      expect(error.code, 'BAD_REQUEST');
      expect(error.message, 'Invalid input');
    });

    test('fromDioError handles 401 unauthorized', () {
      final dioException = DioException(
        requestOptions: RequestOptions(path: '/test'),
        type: DioExceptionType.badResponse,
        response: Response(
          requestOptions: RequestOptions(path: '/test'),
          statusCode: 401,
        ),
      );

      final error = NetworkError.fromDioError(dioException);

      expect(error, isA<NetworkError>());
      expect(error.code, 'UNAUTHORIZED');
      expect(error.message, 'Session expired. Please login again.');
    });

    test('fromDioError handles 403 forbidden', () {
      final dioException = DioException(
        requestOptions: RequestOptions(path: '/test'),
        type: DioExceptionType.badResponse,
        response: Response(
          requestOptions: RequestOptions(path: '/test'),
          statusCode: 403,
        ),
      );

      final error = NetworkError.fromDioError(dioException);

      expect(error, isA<NetworkError>());
      expect(error.code, 'FORBIDDEN');
      expect(
          error.message, "You don't have permission to perform this action.");
    });

    test('fromDioError handles 404 not found', () {
      final dioException = DioException(
        requestOptions: RequestOptions(path: '/test'),
        type: DioExceptionType.badResponse,
        response: Response(
          requestOptions: RequestOptions(path: '/test'),
          statusCode: 404,
        ),
      );

      final error = NetworkError.fromDioError(dioException);

      expect(error, isA<NetworkError>());
      expect(error.code, 'NOT_FOUND');
      expect(error.message, 'Resource not found');
    });

    test('fromDioError handles 500 server error', () {
      final dioException = DioException(
        requestOptions: RequestOptions(path: '/test'),
        type: DioExceptionType.badResponse,
        response: Response(
          requestOptions: RequestOptions(path: '/test'),
          statusCode: 500,
        ),
      );

      final error = NetworkError.fromDioError(dioException);

      expect(error, isA<NetworkError>());
      expect(error.code, 'SERVER_ERROR_500');
    });

    test('fromDioError handles 503 server error', () {
      final dioException = DioException(
        requestOptions: RequestOptions(path: '/test'),
        type: DioExceptionType.badResponse,
        response: Response(
          requestOptions: RequestOptions(path: '/test'),
          statusCode: 503,
        ),
      );

      final error = NetworkError.fromDioError(dioException);

      expect(error, isA<NetworkError>());
      expect(error.code, 'SERVER_ERROR_503');
    });

    test('fromDioError handles cancel', () {
      final dioException = DioException(
        requestOptions: RequestOptions(path: '/test'),
        type: DioExceptionType.cancel,
      );

      final error = NetworkError.fromDioError(dioException);

      expect(error, isA<NetworkError>());
      expect(error.code, 'CANCELLED');
      expect(error.message, 'Request was cancelled');
    });

    test('fromDioError handles unknown with SocketException', () {
      final dioException = DioException(
        requestOptions: RequestOptions(path: '/test'),
        type: DioExceptionType.unknown,
        error: SocketException('Connection refused'),
      );

      final error = NetworkError.fromDioError(dioException);

      expect(error, isA<NetworkError>());
      expect(error.code, 'NO_CONNECTION');
    });
  });

  group('AuthError', () {
    test('unauthorized creates correct message', () {
      final error = AuthError.unauthorized();

      expect(error.message, 'Session expired. Please login again.');
      expect(error.code, 'UNAUTHORIZED');
      expect(error.shouldReport, isTrue);
    });

    test('forbidden creates correct message', () {
      final error = AuthError.forbidden();

      expect(
          error.message, "You don't have permission to perform this action.");
      expect(error.code, 'FORBIDDEN');
    });

    test('invalidCredentials creates correct message', () {
      final error = AuthError.invalidCredentials();

      expect(error.message, 'Invalid email or password.');
      expect(error.code, 'INVALID_CREDENTIALS');
    });

    test('tokenExpired creates correct message', () {
      final error = AuthError.tokenExpired();

      expect(error.message, 'Your session has expired. Please login again.');
      expect(error.code, 'TOKEN_EXPIRED');
    });
  });

  group('ValidationError', () {
    test('creates with message', () {
      final error = ValidationError(message: 'Email is required');

      expect(error.message, 'Email is required');
      expect(error.shouldReport, isFalse);
    });

    test('creates with field errors', () {
      final error = ValidationError(
        message: 'Validation failed',
        fieldErrors: {
          'email': ['Invalid format'],
          'password': ['Too short'],
        },
      );

      expect(error.getFieldError('email'), 'Invalid format');
      expect(error.getFieldError('password'), 'Too short');
      expect(error.getFieldError('unknown'), isNull);
    });

    test('getFieldError returns null when no field errors', () {
      final error = ValidationError(message: 'General error');

      expect(error.getFieldError('email'), isNull);
    });
  });

  group('StorageError', () {
    test('creates with message', () {
      final error = StorageError(message: 'Failed to save data');

      expect(error.message, 'Failed to save data');
      expect(error.shouldLog, isTrue);
    });

    test('notFound creates correct message', () {
      final error = StorageError.notFound('Token');

      expect(error.message, 'Token not found');
      expect(error.code, 'NOT_FOUND');
    });

    test('saveFailed creates correct message', () {
      final error = StorageError.saveFailed('User preferences');

      expect(error.message, 'Failed to save User preferences');
      expect(error.code, 'SAVE_FAILED');
    });

    test('deleteFailed creates correct message', () {
      final error = StorageError.deleteFailed('Record');

      expect(error.message, 'Failed to delete Record');
      expect(error.code, 'DELETE_FAILED');
    });
  });

  group('BusinessError', () {
    test('creates with message', () {
      final error = BusinessError(message: 'Operation not allowed');

      expect(error.message, 'Operation not allowed');
      expect(error.code, isNull);
      expect(error.shouldReport, isFalse);
    });
  });

  group('LocationError', () {
    test('creates with message', () {
      final error = LocationError(message: 'GPS signal lost');

      expect(error.message, 'GPS signal lost');
      expect(error.shouldLog, isTrue);
    });

    test('permissionDenied creates correct message', () {
      final error = LocationError.permissionDenied();

      expect(error.message,
          'Location permission denied. Please enable location access in settings.');
      expect(error.code, 'PERMISSION_DENIED');
    });

    test('serviceDisabled creates correct message', () {
      final error = LocationError.serviceDisabled();

      expect(error.message, 'Location service is disabled. Please enable GPS.');
      expect(error.code, 'SERVICE_DISABLED');
    });

    test('timeout creates correct message', () {
      final error = LocationError.timeout();

      expect(error.message, 'Failed to get location. Please try again.');
      expect(error.code, 'TIMEOUT');
    });

    test('outOfGeofence creates correct message', () {
      final error = LocationError.outOfGeofence();

      expect(error.message, 'You are outside the allowed area.');
      expect(error.code, 'OUT_OF_GEOFENCE');
    });
  });

  group('UnknownError', () {
    test('creates with default message', () {
      final error = UnknownError();

      expect(error.message, 'An unexpected error occurred');
      expect(error.code, 'UNKNOWN');
    });

    test('creates with custom message', () {
      final error = UnknownError(message: 'Something went wrong');

      expect(error.message, 'Something went wrong');
    });

    test('creates with original error', () {
      final original = Exception('Something happened');
      final error = UnknownError(originalError: original);

      expect(error.originalError, original);
    });

    test('fromError creates from exception', () {
      final original = Exception('Test error');
      final stack = StackTrace.current;
      final error = UnknownError.fromError(original, stack);

      expect(error.message, contains('Test error'));
      expect(error.originalError, original);
      expect(error.stackTrace, stack);
    });
  });

  group('AppError.toString', () {
    test('returns message for all error types', () {
      expect(NetworkError(message: 'Net').toString(), 'Net');
      expect(AuthError.unauthorized().toString(),
          'Session expired. Please login again.');
      expect(ValidationError(message: 'Val').toString(), 'Val');
      expect(StorageError(message: 'Stor').toString(), 'Stor');
      expect(BusinessError(message: 'Biz').toString(), 'Biz');
      expect(LocationError(message: 'Loc').toString(), 'Loc');
      expect(UnknownError().toString(), 'An unexpected error occurred');
    });
  });
}
