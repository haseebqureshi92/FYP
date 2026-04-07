import 'package:flutter/material.dart';
import 'package:logging/logging.dart';

/// Global error handler utility for the mental health monitoring app
class ErrorHandler {
  static final Logger _logger = Logger('ErrorHandler');

  /// Handle exceptions and show appropriate error messages to the user
  static void handleError(
    Object error,
    StackTrace stackTrace,
    BuildContext context, {
    String? customMessage,
    bool showSnackBar = true,
    bool logError = true,
  }) {
    // Log the error for debugging purposes
    if (logError) {
      _logger.severe('Error occurred: $error', error, stackTrace);
    }

    // Prepare error message
    String errorMessage = customMessage ?? _getErrorMessage(error);

    // Show snackbar with error message if requested
    if (showSnackBar && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(errorMessage),
          backgroundColor: Colors.red.shade700,
          behavior: SnackBarBehavior.floating,
          margin: const EdgeInsets.all(16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      );
    }

    // Print to console for debugging
    debugPrint('ErrorHandler: $errorMessage');
    debugPrint('Stack trace: $stackTrace');
  }

  /// Get user-friendly error message based on the type of error
  static String _getErrorMessage(Object error) {
    if (error is String) {
      return error;
    } else if (error.toString().toLowerCase().contains('timeout')) {
      return 'Request timed out. Please check your internet connection and try again.';
    } else if (error.toString().toLowerCase().contains('permission')) {
      return 'Permission denied. Please check your app settings.';
    } else if (error.toString().toLowerCase().contains('not found')) {
      return 'Requested resource not found.';
    } else if (error.toString().toLowerCase().contains('network') ||
        error.toString().toLowerCase().contains('connection')) {
      return 'Network error. Please check your internet connection.';
    } else if (error.toString().toLowerCase().contains('auth') ||
        error.toString().toLowerCase().contains('unauthorized')) {
      return 'Authentication error. Please sign in again.';
    } else if (error.toString().toLowerCase().contains('firestore') ||
        error.toString().toLowerCase().contains('database')) {
      return 'Database error. Please try again later.';
    } else if (error.toString().toLowerCase().contains('storage')) {
      return 'Storage error. Please check available space.';
    } else {
      return 'An unexpected error occurred. Please try again.';
    }
  }

  /// Handle Firebase-specific errors
  static String handleFirebaseError(Object error) {
    String errorString = error.toString().toLowerCase();

    if (errorString.contains('user-not-found')) {
      return 'User not found. Please check your credentials.';
    } else if (errorString.contains('wrong-password')) {
      return 'Incorrect password. Please try again.';
    } else if (errorString.contains('email-already-in-use')) {
      return 'Email already in use. Please use a different email.';
    } else if (errorString.contains('weak-password')) {
      return 'Password is too weak. Please use a stronger password.';
    } else if (errorString.contains('invalid-email')) {
      return 'Invalid email format. Please check your email.';
    } else if (errorString.contains('too-many-requests')) {
      return 'Too many requests. Please try again later.';
    } else if (errorString.contains('network-request-failed')) {
      return 'Network error. Please check your internet connection.';
    } else if (errorString.contains('permission-denied')) {
      return 'Permission denied. Please check your account permissions.';
    } else {
      return 'Authentication error occurred. Please try again.';
    }
  }

  /// Wrapper function to safely execute async operations
  static Future<T> safeExecuteAsync<T>(
    Future<T> Function() operation,
    BuildContext context, {
    String? customMessage,
    bool showSnackBar = true,
  }) async {
    try {
      return await operation();
    } catch (error, stackTrace) {
      handleError(error, stackTrace, context,
          customMessage: customMessage, showSnackBar: showSnackBar);
      rethrow; // Re-throw to allow caller to handle if needed
    }
  }

  /// Wrapper function to safely execute synchronous operations
  static T safeExecute<T>(
    T Function() operation,
    BuildContext context, {
    String? customMessage,
    bool showSnackBar = true,
  }) {
    try {
      return operation();
    } catch (error, stackTrace) {
      handleError(error, stackTrace, context,
          customMessage: customMessage, showSnackBar: showSnackBar);
      rethrow; // Re-throw to allow caller to handle if needed
    }
  }
}