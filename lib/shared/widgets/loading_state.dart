import 'package:flutter/material.dart';

/// Loading state widget with multiple variants
class LoadingState extends StatelessWidget {
  final String? message;
  final LoadingStyle style;
  final Color? color;

  const LoadingState({super.key, this.message, this.style = LoadingStyle.spinner, this.color});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final loadingColor = color ?? theme.colorScheme.primary;

    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          _buildLoadingIndicator(loadingColor),
          if (message != null) ...[
            const SizedBox(height: 24),
            Text(
              message!,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildLoadingIndicator(Color color) {
    switch (style) {
      case LoadingStyle.spinner:
        return CircularProgressIndicator(color: color);

      case LoadingStyle.dots:
        return _DotsLoader(color: color);

      case LoadingStyle.pulse:
        return _PulseLoader(color: color);

      case LoadingStyle.skeleton:
        return _SkeletonLoader();
    }
  }
}

enum LoadingStyle { spinner, dots, pulse, skeleton }

/// Animated dots loader
class _DotsLoader extends StatefulWidget {
  final Color color;

  const _DotsLoader({required this.color});

  @override
  State<_DotsLoader> createState() => _DotsLoaderState();
}

class _DotsLoaderState extends State<_DotsLoader> with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: const Duration(milliseconds: 1200))
      ..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 60,
      height: 20,
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, child) {
          return Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: List.generate(3, (index) {
              final delay = index * 0.2;
              final value = (_controller.value - delay) % 1.0;
              final opacity = value < 0.5 ? value * 2 : (1 - value) * 2;

              return Container(
                width: 12,
                height: 12,
                decoration: BoxDecoration(
                  color: widget.color.withValues(alpha: opacity.clamp(0.3, 1.0)),
                  shape: BoxShape.circle,
                ),
              );
            }),
          );
        },
      ),
    );
  }
}

/// Pulse loading animation
class _PulseLoader extends StatefulWidget {
  final Color color;

  const _PulseLoader({required this.color});

  @override
  State<_PulseLoader> createState() => _PulseLoaderState();
}

class _PulseLoaderState extends State<_PulseLoader> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: const Duration(milliseconds: 1000))
      ..repeat(reverse: true);

    _animation = Tween<double>(begin: 0.5, end: 1.0).animate(_controller);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _animation,
      builder: (context, child) {
        return Container(
          width: 60,
          height: 60,
          decoration: BoxDecoration(
            color: widget.color.withValues(alpha: _animation.value),
            shape: BoxShape.circle,
          ),
        );
      },
    );
  }
}

/// Skeleton loader for content placeholders
class _SkeletonLoader extends StatefulWidget {
  @override
  State<_SkeletonLoader> createState() => _SkeletonLoaderState();
}

class _SkeletonLoaderState extends State<_SkeletonLoader> with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: const Duration(milliseconds: 1500))
      ..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 200,
      child: Column(
        children: List.generate(3, (index) {
          return Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: AnimatedBuilder(
              animation: _controller,
              builder: (context, child) {
                return Container(
                  height: 20,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(4),
                    gradient: LinearGradient(
                      begin: Alignment.centerLeft,
                      end: Alignment.centerRight,
                      colors: [Colors.grey.shade300, Colors.grey.shade100, Colors.grey.shade300],
                      stops: [
                        (_controller.value - 0.3).clamp(0.0, 1.0),
                        _controller.value,
                        (_controller.value + 0.3).clamp(0.0, 1.0),
                      ],
                    ),
                  ),
                );
              },
            ),
          );
        }),
      ),
    );
  }
}

/// Overlay loading indicator
class LoadingOverlay {
  static void show(BuildContext context, {String? message, bool barrierDismissible = false}) {
    showDialog(
      context: context,
      barrierDismissible: barrierDismissible,
      barrierColor: Colors.black54,
      builder: (context) => PopScope(
        canPop: barrierDismissible,
        child: Dialog(
          backgroundColor: Colors.transparent,
          elevation: 0,
          child: Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: Theme.of(context).cardColor,
              borderRadius: BorderRadius.circular(16),
            ),
            child: LoadingState(message: message, style: LoadingStyle.spinner),
          ),
        ),
      ),
    );
  }

  static void hide(BuildContext context) {
    Navigator.of(context, rootNavigator: true).pop();
  }
}

/// Extension for easy loading overlay
extension LoadingContext on BuildContext {
  void showLoading([String? message]) {
    LoadingOverlay.show(this, message: message);
  }

  void hideLoading() {
    LoadingOverlay.hide(this);
  }
}

/// Usage Examples:
/// 
/// ```dart
/// // Simple loading
/// LoadingState()
/// 
/// // With message
/// LoadingState(message: 'Loading your data...')
/// 
/// // Different styles
/// LoadingState(style: LoadingStyle.dots)
/// LoadingState(style: LoadingStyle.pulse)
/// LoadingState(style: LoadingStyle.skeleton)
/// 
/// // Overlay
/// context.showLoading('Please wait...');
/// // ... async operation
/// context.hideLoading();
/// 
/// // Or directly
/// LoadingOverlay.show(context, message: 'Saving...');
/// await saveData();
/// LoadingOverlay.hide(context);
/// ```
