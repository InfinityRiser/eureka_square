import 'package:flutter/material.dart';

/// Premium social authentication button
/// Supports Google, Apple, and other providers with beautiful animations
class SocialAuthButton extends StatefulWidget {
  final SocialAuthProvider provider;
  final VoidCallback onPressed;
  final bool isLoading;

  const SocialAuthButton({
    super.key,
    required this.provider,
    required this.onPressed,
    this.isLoading = false,
  });

  @override
  State<SocialAuthButton> createState() => _SocialAuthButtonState();
}

class _SocialAuthButtonState extends State<SocialAuthButton> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;
  bool _isHovered = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(duration: const Duration(milliseconds: 150), vsync: this);
    _scaleAnimation = Tween<double>(
      begin: 1.0,
      end: 0.95,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: GestureDetector(
        onTapDown: (_) => _controller.forward(),
        onTapUp: (_) {
          _controller.reverse();
          if (!widget.isLoading) widget.onPressed();
        },
        onTapCancel: () => _controller.reverse(),
        child: AnimatedBuilder(
          animation: _scaleAnimation,
          builder: (context, child) {
            return Transform.scale(
              scale: _scaleAnimation.value,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                height: 56,
                decoration: BoxDecoration(
                  color: _getBackgroundColor(),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: _getBorderColor(), width: 1.5),
                  boxShadow: _isHovered && !widget.isLoading
                      ? [
                          BoxShadow(
                            color: _getProviderColor().withOpacity(0.2),
                            blurRadius: 12,
                            offset: const Offset(0, 4),
                          ),
                        ]
                      : [],
                ),
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    borderRadius: BorderRadius.circular(12),
                    onTap: widget.isLoading ? null : widget.onPressed,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 24),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          if (widget.isLoading)
                            SizedBox(
                              width: 24,
                              height: 24,
                              child: CircularProgressIndicator(
                                strokeWidth: 2.5,
                                valueColor: AlwaysStoppedAnimation<Color>(_getProviderColor()),
                              ),
                            )
                          else
                            _buildProviderIcon(),
                          const SizedBox(width: 16),
                          Text(
                            widget.isLoading
                                ? 'Signing in...'
                                : 'Continue with ${widget.provider.name}',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              color: _getTextColor(),
                              letterSpacing: 0.2,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildProviderIcon() {
    switch (widget.provider) {
      case SocialAuthProvider.google:
        return _GoogleIcon();
      case SocialAuthProvider.apple:
        return Icon(Icons.apple, size: 28, color: _getProviderColor());
    }
  }

  Color _getProviderColor() {
    switch (widget.provider) {
      case SocialAuthProvider.google:
        return const Color(0xFF4285F4);
      case SocialAuthProvider.apple:
        return Colors.black;
    }
  }

  Color _getBackgroundColor() {
    if (widget.isLoading) return Colors.grey.shade100;

    switch (widget.provider) {
      case SocialAuthProvider.google:
        return Colors.white;
      case SocialAuthProvider.apple:
        return Colors.white;
    }
  }

  Color _getBorderColor() {
    if (widget.isLoading) return Colors.grey.shade300;
    if (_isHovered) return _getProviderColor();

    return Colors.grey.shade300;
  }

  Color _getTextColor() {
    if (widget.isLoading) return Colors.grey.shade600;
    return Colors.black87;
  }
}

/// Google icon SVG widget
class _GoogleIcon extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      width: 24,
      height: 24,
      decoration: BoxDecoration(borderRadius: BorderRadius.circular(4)),
      child: CustomPaint(painter: _GoogleIconPainter()),
    );
  }
}

class _GoogleIconPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..style = PaintingStyle.fill;

    // Google "G" simplified representation
    // Blue
    paint.color = const Color(0xFF4285F4);
    canvas.drawRect(
      Rect.fromLTWH(0, size.height * 0.4, size.width * 0.4, size.height * 0.2),
      paint,
    );

    // Red
    paint.color = const Color(0xFFEA4335);
    canvas.drawRect(Rect.fromLTWH(0, 0, size.width * 0.4, size.height * 0.4), paint);

    // Yellow
    paint.color = const Color(0xFFFBBC05);
    canvas.drawRect(
      Rect.fromLTWH(0, size.height * 0.6, size.width * 0.4, size.height * 0.4),
      paint,
    );

    // Green
    paint.color = const Color(0xFF34A853);
    canvas.drawRect(
      Rect.fromLTWH(size.width * 0.4, size.height * 0.4, size.width * 0.6, size.height * 0.2),
      paint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Social auth provider enum
enum SocialAuthProvider {
  google('Google'),
  apple('Apple');

  final String name;
  const SocialAuthProvider(this.name);
}
