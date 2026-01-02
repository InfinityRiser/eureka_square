import 'package:flutter/material.dart';

/// Snackbar service for showing notifications
class SnackBarService {
  static final GlobalKey<ScaffoldMessengerState> scaffoldMessengerKey =
      GlobalKey<ScaffoldMessengerState>();

  /// Show success snackbar
  static void showSuccess(String message) {
    _showSnackBar(
      message: message,
      icon: Icons.check_circle_outline,
      backgroundColor: Colors.green,
    );
  }

  /// Show error snackbar
  static void showError(String message) {
    _showSnackBar(message: message, icon: Icons.error_outline, backgroundColor: Colors.red);
  }

  /// Show info snackbar
  static void showInfo(String message) {
    _showSnackBar(message: message, icon: Icons.info_outline, backgroundColor: Colors.blue);
  }

  /// Show warning snackbar
  static void showWarning(String message) {
    _showSnackBar(
      message: message,
      icon: Icons.warning_amber_outlined,
      backgroundColor: Colors.orange,
    );
  }

  /// Show custom snackbar
  static void showCustom({
    required String message,
    IconData? icon,
    Color? backgroundColor,
    Duration duration = const Duration(seconds: 4),
    SnackBarAction? action,
  }) {
    _showSnackBar(
      message: message,
      icon: icon,
      backgroundColor: backgroundColor,
      duration: duration,
      action: action,
    );
  }

  /// Internal method to show snackbar
  static void _showSnackBar({
    required String message,
    IconData? icon,
    Color? backgroundColor,
    Duration duration = const Duration(seconds: 4),
    SnackBarAction? action,
  }) {
    scaffoldMessengerKey.currentState?.showSnackBar(
      SnackBar(
        content: Row(
          children: [
            if (icon != null) ...[Icon(icon, color: Colors.white), const SizedBox(width: 12)],
            Expanded(
              child: Text(message, style: const TextStyle(color: Colors.white)),
            ),
          ],
        ),
        backgroundColor: backgroundColor,
        duration: duration,
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.all(16),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        action: action,
      ),
    );
  }

  /// Hide current snackbar
  static void hide() {
    scaffoldMessengerKey.currentState?.hideCurrentSnackBar();
  }

  /// Clear all snackbars
  static void clearAll() {
    scaffoldMessengerKey.currentState?.clearSnackBars();
  }
}
