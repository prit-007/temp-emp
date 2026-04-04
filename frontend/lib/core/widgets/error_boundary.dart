import 'package:flutter/material.dart';
import '../errors/app_error.dart';
import '../services/error_handler.dart';
import '../widgets/empty_state.dart';

/// Error boundary widget that catches errors in its child tree
class ErrorBoundary extends StatefulWidget {
  final Widget child;
  final Widget Function(AppError error, VoidCallback reset)? errorBuilder;
  final Function(AppError error)? onError;
  final bool showErrorDetails;

  const ErrorBoundary({
    super.key,
    required this.child,
    this.errorBuilder,
    this.onError,
    this.showErrorDetails = false,
  });

  @override
  State<ErrorBoundary> createState() => _ErrorBoundaryState();
}

class _ErrorBoundaryState extends State<ErrorBoundary> {
  AppError? _error;

  @override
  Widget build(BuildContext context) {
    if (_error != null) {
      // Show error UI
      if (widget.errorBuilder != null) {
        return widget.errorBuilder!(_error!, _reset);
      }

      return ErrorStateWidget(
        title: 'Something went wrong',
        message: _error!.userMessage,
        errorDetails:
            widget.showErrorDetails ? _error!.originalError?.toString() : null,
        showDetails: widget.showErrorDetails,
        onRetry: _reset,
      );
    }

    // Wrap child with error handling
    return ErrorCatcher(
      onError: _handleError,
      child: widget.child,
    );
  }

  void _handleError(dynamic error, StackTrace stackTrace) {
    final appError = ErrorHandler().handleError(error, stackTrace);
    widget.onError?.call(appError);

    setState(() {
      _error = appError;
    });
  }

  void _reset() {
    setState(() {
      _error = null;
    });
  }
}

/// Internal widget to catch errors
class ErrorCatcher extends StatefulWidget {
  final Widget child;
  final Function(dynamic error, StackTrace stackTrace) onError;

  const ErrorCatcher({
    super.key,
    required this.child,
    required this.onError,
  });

  @override
  State<ErrorCatcher> createState() => _ErrorCatcherState();
}

class _ErrorCatcherState extends State<ErrorCatcher> {
  @override
  Widget build(BuildContext context) {
    return widget.child;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Errors in didChangeDependencies are caught
    ErrorWidget.builder = (FlutterErrorDetails details) {
      widget.onError(details.exception, details.stack ?? StackTrace.current);
      return const SizedBox.shrink();
    };
  }
}

/// Async error boundary for FutureBuilder and StreamBuilder
class AsyncErrorBoundary<T> extends StatelessWidget {
  final AsyncSnapshot<T> snapshot;
  final Widget Function(T data) builder;
  final Widget Function(AppError error)? errorBuilder;
  final Widget? loadingWidget;
  final VoidCallback? onRetry;

  const AsyncErrorBoundary({
    super.key,
    required this.snapshot,
    required this.builder,
    this.errorBuilder,
    this.loadingWidget,
    this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    if (snapshot.hasError) {
      final appError = ErrorHandler().handleError(snapshot.error);

      if (errorBuilder != null) {
        return errorBuilder!(appError);
      }

      return ErrorStateWidget(
        title: 'Error loading data',
        message: appError.userMessage,
        onRetry: onRetry,
      );
    }

    if (snapshot.connectionState == ConnectionState.waiting) {
      return loadingWidget ?? const LoadingStateWidget();
    }

    if (!snapshot.hasData) {
      return const EmptyState(
        icon: Icons.inbox_outlined,
        title: 'No data available',
      );
    }

    return builder(snapshot.data as T);
  }
}

/// Result wrapper for operations that can fail
class Result<T> {
  final T? data;
  final AppError? error;

  const Result.success(this.data) : error = null;
  const Result.failure(this.error) : data = null;

  bool get isSuccess => data != null;
  bool get isFailure => error != null;

  /// Execute action if successful
  Result<T> onSuccess(void Function(T data) action) {
    if (isSuccess) {
      action(data as T);
    }
    return this;
  }

  /// Execute action if failed
  Result<T> onFailure(void Function(AppError error) action) {
    if (isFailure) {
      action(error!);
    }
    return this;
  }

  /// Transform success value
  Result<R> map<R>(R Function(T data) transform) {
    if (isSuccess) {
      try {
        return Result.success(transform(data as T));
      } catch (e, stack) {
        return Result.failure(ErrorHandler().handleError(e, stack));
      }
    }
    return Result.failure(error!);
  }

  /// Get value or throw error
  T getOrThrow() {
    if (isSuccess) {
      return data as T;
    }
    throw error!;
  }

  /// Get value or default
  T getOrElse(T defaultValue) {
    return data ?? defaultValue;
  }
}

/// Extension for wrapping functions with error handling
extension SafeExecute on Function {
  /// Execute function and catch errors
  Future<Result<T>> executeSafely<T>() async {
    try {
      final result = await Function.apply(this, []);
      return Result.success(result as T);
    } catch (e, stack) {
      final appError = ErrorHandler().handleError(e, stack);
      return Result.failure(appError);
    }
  }
}
