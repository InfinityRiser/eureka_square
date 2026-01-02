import 'package:flutter/material.dart';

/// Error state widget with retry capability
class ErrorState extends StatelessWidget {
  final String? title;
  final String message;
  final String? actionLabel;
  final VoidCallback? onRetry;
  final ErrorType type;
  final IconData? customIcon;

  const ErrorState({
    super.key,
    this.title,
    required this.message,
    this.actionLabel,
    this.onRetry,
    this.type = ErrorType.general,
    this.customIcon,
  });

  /// Factory constructors for common error types
  factory ErrorState.network({VoidCallback? onRetry, String? message}) {
    return ErrorState(
      type: ErrorType.network,
      title: 'No Internet Connection',
      message: message ?? 'Please check your internet connection and try again',
      actionLabel: 'Retry',
      onRetry: onRetry,
    );
  }

  factory ErrorState.notFound({String? message}) {
    return ErrorState(
      type: ErrorType.notFound,
      title: 'Not Found',
      message: message ?? 'The requested resource was not found',
    );
  }

  factory ErrorState.serverError({VoidCallback? onRetry, String? message}) {
    return ErrorState(
      type: ErrorType.server,
      title: 'Server Error',
      message: message ?? 'Something went wrong on our end. Please try again later',
      actionLabel: 'Retry',
      onRetry: onRetry,
    );
  }

  factory ErrorState.unauthorized({VoidCallback? onAction}) {
    return ErrorState(
      type: ErrorType.unauthorized,
      title: 'Access Denied',
      message: 'You don\'t have permission to access this resource',
      actionLabel: 'Go Back',
      onRetry: onAction,
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Icon
            Container(
              width: 120,
              height: 120,
              decoration: BoxDecoration(
                color: _getErrorColor(colorScheme).withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(customIcon ?? _getIcon(), size: 64, color: _getErrorColor(colorScheme)),
            ),

            const SizedBox(height: 32),

            // Title
            if (title != null)
              Text(
                title!,
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: colorScheme.onSurface,
                ),
                textAlign: TextAlign.center,
              ),

            const SizedBox(height: 12),

            // Message
            Text(
              message,
              style: theme.textTheme.bodyLarge?.copyWith(
                color: colorScheme.onSurface.withValues(alpha: 0.6),
              ),
              textAlign: TextAlign.center,
            ),

            const SizedBox(height: 32),

            // Action button
            if (onRetry != null && actionLabel != null)
              FilledButton.icon(
                onPressed: onRetry,
                icon: Icon(_getActionIcon()),
                label: Text(actionLabel!),
                style: FilledButton.styleFrom(
                  backgroundColor: _getErrorColor(colorScheme),
                  padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
                ),
              ),
          ],
        ),
      ),
    );
  }

  IconData _getIcon() {
    switch (type) {
      case ErrorType.network:
        return Icons.wifi_off_rounded;
      case ErrorType.server:
        return Icons.error_outline_rounded;
      case ErrorType.notFound:
        return Icons.search_off_rounded;
      case ErrorType.unauthorized:
        return Icons.lock_outline_rounded;
      case ErrorType.general:
        return Icons.warning_amber_rounded;
    }
  }

  IconData _getActionIcon() {
    switch (type) {
      case ErrorType.network:
      case ErrorType.server:
        return Icons.refresh_rounded;
      default:
        return Icons.arrow_back_rounded;
    }
  }

  Color _getErrorColor(ColorScheme colorScheme) {
    switch (type) {
      case ErrorType.network:
        return Colors.orange;
      case ErrorType.server:
      case ErrorType.general:
        return colorScheme.error;
      case ErrorType.notFound:
        return Colors.grey;
      case ErrorType.unauthorized:
        return Colors.red;
    }
  }
}

enum ErrorType { network, server, notFound, unauthorized, general }

/// Empty state widget
class EmptyState extends StatelessWidget {
  final String? title;
  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;
  final IconData icon;
  final Widget? illustration;

  const EmptyState({
    super.key,
    this.title,
    required this.message,
    this.actionLabel,
    this.onAction,
    this.icon = Icons.inbox_rounded,
    this.illustration,
  });

  /// Common empty states
  factory EmptyState.noResults({String? message, VoidCallback? onAction}) {
    return EmptyState(
      title: 'No Results Found',
      message: message ?? 'Try adjusting your search or filters',
      icon: Icons.search_off_rounded,
      actionLabel: onAction != null ? 'Clear Filters' : null,
      onAction: onAction,
    );
  }

  factory EmptyState.noData({String? message, VoidCallback? onAction, String? actionLabel}) {
    return EmptyState(
      title: 'No Data Yet',
      message: message ?? 'There\'s nothing here yet',
      icon: Icons.inbox_rounded,
      actionLabel: actionLabel,
      onAction: onAction,
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Illustration or icon
            if (illustration != null)
              illustration!
            else
              Container(
                width: 120,
                height: 120,
                decoration: BoxDecoration(
                  color: colorScheme.primaryContainer.withValues(alpha: 0.3),
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, size: 64, color: colorScheme.primary.withValues(alpha: 0.6)),
              ),

            const SizedBox(height: 32),

            // Title
            if (title != null)
              Text(
                title!,
                style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
                textAlign: TextAlign.center,
              ),

            const SizedBox(height: 12),

            // Message
            Text(
              message,
              style: theme.textTheme.bodyLarge?.copyWith(
                color: colorScheme.onSurface.withValues(alpha: 0.6),
              ),
              textAlign: TextAlign.center,
            ),

            // Action button
            if (onAction != null && actionLabel != null) ...[
              const SizedBox(height: 32),
              OutlinedButton(
                onPressed: onAction,
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
                ),
                child: Text(actionLabel!),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Snackbar helper for quick error/success messages
class SnackBarHelper {
  static void showError(
    BuildContext context,
    String message, {
    Duration duration = const Duration(seconds: 4),
    SnackBarAction? action,
  }) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.error_outline, color: Colors.white),
            const SizedBox(width: 12),
            Expanded(child: Text(message)),
          ],
        ),
        backgroundColor: Theme.of(context).colorScheme.error,
        duration: duration,
        action: action,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  static void showSuccess(
    BuildContext context,
    String message, {
    Duration duration = const Duration(seconds: 3),
  }) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.check_circle_outline, color: Colors.white),
            const SizedBox(width: 12),
            Expanded(child: Text(message)),
          ],
        ),
        backgroundColor: Colors.green,
        duration: duration,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  static void showInfo(
    BuildContext context,
    String message, {
    Duration duration = const Duration(seconds: 3),
  }) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.info_outline, color: Colors.white),
            const SizedBox(width: 12),
            Expanded(child: Text(message)),
          ],
        ),
        backgroundColor: Colors.blue,
        duration: duration,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }
}

/// Extension for easy snackbar usage
extension SnackBarContext on BuildContext {
  void showErrorSnackBar(String message) {
    SnackBarHelper.showError(this, message);
  }

  void showSuccessSnackBar(String message) {
    SnackBarHelper.showSuccess(this, message);
  }

  void showInfoSnackBar(String message) {
    SnackBarHelper.showInfo(this, message);
  }
}

/// Usage Examples:
/// 
/// ```dart
/// // Error states
/// ErrorState.network(onRetry: () => refetch())
/// ErrorState.serverError(onRetry: () => refetch())
/// ErrorState.notFound()
/// ErrorState.unauthorized(onAction: () => context.go('/login'))
/// 
/// // Custom error
/// ErrorState(
///   title: 'Something went wrong',
///   message: 'Please try again',
///   actionLabel: 'Retry',
///   onRetry: () => refetch(),
/// )
/// 
/// // Empty states
/// EmptyState.noResults()
/// EmptyState.noData(
///   message: 'No posts yet',
///   actionLabel: 'Create Post',
///   onAction: () => createPost(),
/// )
/// 
/// // Snackbars
/// context.showErrorSnackBar('Failed to save');
/// context.showSuccessSnackBar('Saved successfully');
/// context.showInfoSnackBar('Processing...');
/// ```
