import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:loading_animation_widget/loading_animation_widget.dart';
import '../theme/app_theme.dart';

class NeonButton extends StatefulWidget {
  final String label;
  final VoidCallback? onPressed;
  final bool isLoading;
  final double? width;
  final LinearGradient? gradient;
  final IconData? icon;

  const NeonButton({
    super.key,
    required this.label,
    this.onPressed,
    this.isLoading = false,
    this.width,
    this.gradient,
    this.icon,
  });

  @override
  State<NeonButton> createState() => _NeonButtonState();
}

class _NeonButtonState extends State<NeonButton> {
  bool _pressed = false;
  bool _hovered = false;

  void _handleTapDown(_) {
    if (widget.onPressed == null || widget.isLoading) return;
    HapticFeedback.lightImpact();
    setState(() => _pressed = true);
  }

  void _handleTapUp(_) {
    if (widget.onPressed == null || widget.isLoading) return;
    setState(() => _pressed = false);
    widget.onPressed?.call();
  }

  @override
  Widget build(BuildContext context) {
    final grad = widget.gradient ?? AppTheme.primaryGradient;
    final isDisabled = widget.onPressed == null || widget.isLoading;

    return MouseRegion(
      cursor: isDisabled ? MouseCursor.defer : SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = !isDisabled),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        onTapDown: _handleTapDown,
        onTapUp: _handleTapUp,
        onTapCancel: () => setState(() => _pressed = false),
        child: TweenAnimationBuilder<double>(
          tween: Tween(
            begin: 1.0,
            end: _pressed ? 0.96 : (_hovered ? 1.02 : 1.0),
          ),
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOutQuart,
          builder: (context, scale, child) {
            return Transform.scale(scale: scale, child: child);
          },
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            width: widget.width,
            padding: const EdgeInsets.symmetric(horizontal: 36, vertical: 20),
            decoration: BoxDecoration(
              gradient: isDisabled ? null : grad,
              color: isDisabled
                  ? AppTheme.textMuted.withValues(alpha: 0.3)
                  : null,
              borderRadius: BorderRadius.circular(100),
              border: Border.all(
                color: Colors.white.withValues(alpha: isDisabled ? 0 : 0.3),
                width: 1.5,
              ),
              boxShadow: _hovered && !isDisabled
                  ? [
                      BoxShadow(
                        color: grad.colors.first.withValues(alpha: 0.4),
                        blurRadius: 20,
                        spreadRadius: 1,
                        offset: const Offset(0, 6),
                      ),
                    ]
                  : (isDisabled
                        ? []
                        : [
                            BoxShadow(
                              color: grad.colors.first.withValues(alpha: 0.2),
                              blurRadius: 10,
                              offset: const Offset(0, 4),
                            ),
                          ]),
            ),
            child: widget.isLoading
                ? LoadingAnimationWidget.staggeredDotsWave(
                    color: Colors.white,
                    size: 24,
                  )
                : Row(
                    mainAxisSize: MainAxisSize.min,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      if (widget.icon != null) ...[
                        Icon(widget.icon, color: Colors.white, size: 20),
                        const SizedBox(width: 10),
                      ],
                      Text(
                        widget.label,
                        style: Theme.of(context).textTheme.labelLarge,
                      ),
                    ],
                  ),
          ),
        ),
      ),
    );
  }
}
