import 'package:flutter/material.dart';
import 'logger.dart';

/// Centralized error handling utility
class ErrorHandler {
  /// Handles errors and returns user-friendly messages
  static String getUserFriendlyMessage(dynamic error) {
    if (error == null) return 'An unknown error occurred';

    final errorString = error.toString().toLowerCase();

    // Network errors
    if (errorString.contains('socket') ||
        errorString.contains('network') ||
        errorString.contains('connection')) {
      return 'Network connection error. Please check your internet connection.';
    }

    // Authentication errors
    if (errorString.contains('auth') ||
        errorString.contains('unauthorized') ||
        errorString.contains('forbidden')) {
      return 'Authentication error. Please log in again.';
    }

    // Timeout errors
    if (errorString.contains('timeout')) {
      return 'Request timed out. Please try again.';
    }

    // Database errors
    if (errorString.contains('unique constraint') ||
        errorString.contains('duplicate')) {
      return 'This record already exists.';
    }

    if (errorString.contains('foreign key')) {
      return 'Cannot perform this action due to related records.';
    }

    // Validation errors
    if (errorString.contains('validation') ||
        errorString.contains('invalid')) {
      return 'Invalid data provided. Please check your input.';
    }

    // Permission errors
    if (errorString.contains('permission') ||
        errorString.contains('access denied')) {
      return 'You do not have permission to perform this action.';
    }

    // File errors
    if (errorString.contains('file') ||
        errorString.contains('storage')) {
      return 'File operation failed. Please try again.';
    }

    // Default message
    return 'An error occurred. Please try again.';
  }

  /// Logs error with context
  static void logError(
    dynamic error, {
    StackTrace? stackTrace,
    String? context,
    Map<String, dynamic>? additionalInfo,
  }) {
    final message = StringBuffer();
    
    if (context != null) {
      message.writeln('Context: $context');
    }
    
    message.writeln('Error: $error');
    
    if (additionalInfo != null && additionalInfo.isNotEmpty) {
      message.writeln('Additional Info: $additionalInfo');
    }
    
    if (stackTrace != null) {
      message.writeln('Stack Trace: $stackTrace');
    }

    Logger.error(message.toString());
  }

  /// Shows error dialog
  static void showErrorDialog(
    BuildContext context,
    dynamic error, {
    String? title,
    VoidCallback? onRetry,
  }) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title ?? 'Error'),
        content: Text(getUserFriendlyMessage(error)),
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

  /// Shows error snackbar
  static void showErrorSnackBar(
    BuildContext context,
    dynamic error, {
    Duration duration = const Duration(seconds: 4),
  }) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(getUserFriendlyMessage(error)),
        backgroundColor: Colors.red,
        duration: duration,
        action: SnackBarAction(
          label: 'Dismiss',
          textColor: Colors.white,
          onPressed: () {
            ScaffoldMessenger.of(context).hideCurrentSnackBar();
          },
        ),
      ),
    );
  }

  /// Handles async operations with error handling
  static Future<T?> handleAsync<T>(
    Future<T> Function() operation, {
    String? context,
    bool showError = true,
    BuildContext? errorContext,
  }) async {
    try {
      return await operation();
    } catch (error, stackTrace) {
      logError(
        error,
        stackTrace: stackTrace,
        context: context,
      );

      if (showError && errorContext != null) {
        showErrorSnackBar(errorContext, error);
      }

      return null;
    }
  }

  /// Validates and executes operation
  static Future<T?> validateAndExecute<T>(
    Future<T> Function() operation, {
    required List<String?> validations,
    String? context,
    BuildContext? errorContext,
  }) async {
    // Check validations
    for (final validation in validations) {
      if (validation != null) {
        if (errorContext != null) {
          showErrorSnackBar(errorContext, validation);
        }
        return null;
      }
    }

    // Execute operation
    return await handleAsync(
      operation,
      context: context,
      errorContext: errorContext,
    );
  }

  /// Handles errors with recovery
  static Future<T?> handleWithRecovery<T>(
    Future<T> Function() operation, {
    Future<T> Function()? recovery,
    String? context,
    BuildContext? errorContext,
  }) async {
    try {
      return await operation();
    } catch (error, stackTrace) {
      logError(
        error,
        stackTrace: stackTrace,
        context: context,
      );

      if (recovery != null) {
        try {
          Logger.info('Attempting recovery for: $context');
          return await recovery();
        } catch (recoveryError, recoveryStackTrace) {
          logError(
            recoveryError,
            stackTrace: recoveryStackTrace,
            context: 'Recovery failed for: $context',
          );
        }
      }

      if (errorContext != null) {
        showErrorSnackBar(errorContext, error);
      }

      return null;
    }
  }

  /// Retries operation with exponential backoff
  static Future<T?> retryWithBackoff<T>(
    Future<T> Function() operation, {
    int maxAttempts = 3,
    Duration initialDelay = const Duration(seconds: 1),
    double backoffMultiplier = 2.0,
    String? context,
  }) async {
    int attempt = 0;
    Duration delay = initialDelay;

    while (attempt < maxAttempts) {
      try {
        return await operation();
      } catch (error, stackTrace) {
        attempt++;
        
        if (attempt >= maxAttempts) {
          logError(
            error,
            stackTrace: stackTrace,
            context: '$context (Failed after $maxAttempts attempts)',
          );
          rethrow;
        }

        Logger.warning(
          'Attempt $attempt failed for: $context. Retrying in ${delay.inSeconds}s...',
        );

        await Future.delayed(delay);
        delay = Duration(
          milliseconds: (delay.inMilliseconds * backoffMultiplier).round(),
        );
      }
    }

    return null;
  }

  /// Checks if error is a network error
  static bool isNetworkError(dynamic error) {
    final errorString = error.toString().toLowerCase();
    return errorString.contains('socket') ||
        errorString.contains('network') ||
        errorString.contains('connection') ||
        errorString.contains('timeout');
  }

  /// Checks if error is an authentication error
  static bool isAuthError(dynamic error) {
    final errorString = error.toString().toLowerCase();
    return errorString.contains('auth') ||
        errorString.contains('unauthorized') ||
        errorString.contains('forbidden') ||
        errorString.contains('token');
  }

  /// Checks if error is a validation error
  static bool isValidationError(dynamic error) {
    final errorString = error.toString().toLowerCase();
    return errorString.contains('validation') ||
        errorString.contains('invalid') ||
        errorString.contains('required');
  }

  /// Checks if error is a permission error
  static bool isPermissionError(dynamic error) {
    final errorString = error.toString().toLowerCase();
    return errorString.contains('permission') ||
        errorString.contains('access denied') ||
        errorString.contains('forbidden');
  }
}

/// Error recovery strategies
class ErrorRecovery {
  /// Saves data locally as a draft
  static Future<void> saveDraft(Map<String, dynamic> data, String key) async {
    try {
      Logger.info('Saving draft: $key');
      // Implementation would save to local storage
      // await LocalStorage.save(key, data);
    } catch (error) {
      Logger.error('Failed to save draft: $error');
    }
  }

  /// Queues operation for retry
  static Future<void> queueForRetry(
    String operationId,
    Map<String, dynamic> data,
  ) async {
    try {
      Logger.info('Queuing operation for retry: $operationId');
      // Implementation would add to retry queue
      // await RetryQueue.add(operationId, data);
    } catch (error) {
      Logger.error('Failed to queue operation: $error');
    }
  }

  /// Reverts changes
  static Future<void> revertChanges(String entityId, String entityType) async {
    try {
      Logger.info('Reverting changes for $entityType: $entityId');
      // Implementation would revert to previous state
      // await StateManager.revert(entityId, entityType);
    } catch (error) {
      Logger.error('Failed to revert changes: $error');
    }
  }
}
