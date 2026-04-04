import 'dart:async';
import 'dart:developer' as developer;
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import '../errors/app_error.dart';
import '../widgets/empty_state.dart';

/// Global error handler service
class ErrorHandler {
  static final ErrorHandler _instance = ErrorHandler._internal();
  factory ErrorHandler() => _instance;
  ErrorHandler._internal();

  /// Error log storage (in-memory for now, can be persisted later)
  final List<ErrorLog> _errorLogs = [];
  final int _maxLogs = 100;

  /// Error callback for custom handling
  Function(AppError)? onError;

  /// Initialize error handler
  void initialize() {
    // Catch all Flutter framework errors
    FlutterError.onError = (FlutterErrorDetails details) {
      _handleFlutterError(details);
    };

    // Catch errors outside Flutter framework (async errors)
    PlatformDispatcher.instance.onError = (error, stack) {
      _handlePlatformError(error, stack);
      return true;
    };

    developer.log('ErrorHandler initialized', name: 'ErrorHandler');
  }

  /// Handle Flutter framework errors
  void _handleFlutterError(FlutterErrorDetails details) {
    final appError = UnknownError.fromError(
      details.exception,
      details.stack,
    );

    _logError(appError, details.stack);

    // In debug mode, show the red screen
    if (kDebugMode) {
      FlutterError.dumpErrorToConsole(details);
    }
  }

  /// Handle platform/async errors
  bool _handlePlatformError(Object error, StackTrace stack) {
    final appError = _convertToAppError(error, stack);
    _logError(appError, stack);
    return true;
  }

  /// Handle and convert errors to AppError
  AppError handleError(dynamic error, [StackTrace? stackTrace]) {
    final appError = _convertToAppError(error, stackTrace);
    _logError(appError, stackTrace);
    onError?.call(appError);
    return appError;
  }

  /// Convert any error to AppError
  AppError _convertToAppError(dynamic error, [StackTrace? stackTrace]) {
    if (error is AppError) {
      return error;
    }

    // Add more specific conversions as needed
    return UnknownError.fromError(error, stackTrace);
  }

  /// Log error
  void _logError(AppError error, [StackTrace? stackTrace]) {
    // Add to in-memory log
    _errorLogs.add(ErrorLog(
      error: error,
      stackTrace: stackTrace,
      timestamp: DateTime.now(),
    ));

    // Keep only last N logs
    if (_errorLogs.length > _maxLogs) {
      _errorLogs.removeAt(0);
    }

    // Log to console
    if (kDebugMode) {
      developer.log(
        error.message,
        name: 'ErrorHandler',
        error: error,
        stackTrace: stackTrace,
        level: 1000, // Severe
      );
    }

    // Report to error tracking service if needed
    if (error.shouldReport && kReleaseMode) {
      _reportError(error, stackTrace);
    }
  }

  /// Report error to external service (e.g., Sentry, Firebase Crashlytics)
  Future<void> _reportError(AppError error, [StackTrace? stackTrace]) async {
    // TODO: Implement error reporting to external service
    // Example: Sentry.captureException(error, stackTrace: stackTrace);
    developer.log(
      'Reporting error: ${error.message}',
      name: 'ErrorHandler',
      level: 900,
    );
  }

  /// Get error logs
  List<ErrorLog> get errorLogs => List.unmodifiable(_errorLogs);

  /// Clear error logs
  void clearLogs() {
    _errorLogs.clear();
  }

  /// Show error dialog
  static void showErrorDialog(
    BuildContext context,
    AppError error, {
    VoidCallback? onRetry,
  }) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Error'),
        content: Text(error.userMessage),
        actions: [
          if (onRetry != null)
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
                onRetry();
              },
              child: const Text('Retry'),
            ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  /// Show error snackbar
  static void showErrorSnackbar(
    BuildContext context,
    AppError error, {
    Duration duration = const Duration(seconds: 4),
    VoidCallback? onRetry,
  }) {
    final theme = Theme.of(context);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(error.userMessage),
        backgroundColor: theme.colorScheme.error,
        duration: duration,
        action: onRetry != null
            ? SnackBarAction(
                label: 'Retry',
                textColor: Colors.white,
                onPressed: onRetry,
              )
            : null,
      ),
    );
  }

  /// Build error widget for display
  static Widget buildErrorWidget(
    AppError error, {
    VoidCallback? onRetry,
    bool showDetails = false,
  }) {
    return ErrorStateWidget(
      title: 'Something went wrong',
      message: error.userMessage,
      errorDetails: showDetails ? error.originalError?.toString() : null,
      onRetry: onRetry,
      showDetails: showDetails && kDebugMode,
    );
  }
}

/// Error log entry
class ErrorLog {
  final AppError error;
  final StackTrace? stackTrace;
  final DateTime timestamp;

  ErrorLog({
    required this.error,
    this.stackTrace,
    required this.timestamp,
  });
}

/// Extension for easy error handling in widgets
extension ErrorHandlerExtension on BuildContext {
  void showError(AppError error, {VoidCallback? onRetry}) {
    ErrorHandler.showErrorSnackbar(this, error, onRetry: onRetry);
  }

  void showErrorDialog(AppError error, {VoidCallback? onRetry}) {
    ErrorHandler.showErrorDialog(this, error, onRetry: onRetry);
  }
}
