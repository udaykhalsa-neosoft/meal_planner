import 'dart:ui';
import 'package:flutter/material.dart';
import 'app_theme.dart';

class GlassContainer extends StatefulWidget {
  final Widget child;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final double borderRadius;
  final double? width;
  final double? height;
  final bool enableHoverPhysics;
  final Color? glowColor;
  final Color? customBg;
  final VoidCallback? onTap;

  const GlassContainer({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(24.0),
    this.margin,
    this.borderRadius = AppTheme.bentoRadius,
    this.width,
    this.height,
    this.enableHoverPhysics = true,
    this.glowColor,
    this.customBg,
    this.onTap,
  });

  @override
  State<GlassContainer> createState() => _GlassContainerState();
}

class _GlassContainerState extends State<GlassContainer> {
  bool _isHovered = false;
  bool _isPressed = false;

  @override
  Widget build(BuildContext context) {
    final Color bg = widget.customBg ?? AppTheme.glassBg;
    final Color glow = widget.glowColor ?? AppTheme.highlight;

    Widget container = AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeOutCubic,
      width: widget.width,
      height: widget.height,
      margin: widget.margin,
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(widget.borderRadius),
        border: Border.all(
          color: _isHovered && widget.enableHoverPhysics
              ? glow.withValues(alpha: 0.4)
              : AppTheme.glassBorder,
          width: _isHovered && widget.enableHoverPhysics ? 1.5 : 1.5,
        ),
        boxShadow: [
          const BoxShadow(
            color: Color(0x0A000000),
            blurRadius: 40,
            offset: Offset(0, 20),
            spreadRadius: -5,
          ),
          if (_isHovered && widget.enableHoverPhysics)
            BoxShadow(
              color: glow.withValues(alpha: 0.15),
              blurRadius: 25,
              spreadRadius: 2,
              offset: const Offset(0, 10),
            )
          else
            const BoxShadow(
              color: Color(0x05000000),
              blurRadius: 10,
              offset: Offset(0, 4),
            ),
        ],
      ),
      child: Stack(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(widget.borderRadius - 2),
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 32.0, sigmaY: 32.0),
              child: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      Colors.white.withValues(alpha: 0.2),
                      Colors.transparent,
                    ],
                  ),
                ),
                padding: widget.padding ?? EdgeInsets.zero,
                child: widget.child,
              ),
            ),
          ),
        ],
      ),
    );

    if (widget.onTap != null || widget.enableHoverPhysics) {
      container = MouseRegion(
        onEnter: (_) => setState(() => _isHovered = true),
        onExit: (_) => setState(() => _isHovered = false),
        cursor: widget.onTap != null
            ? SystemMouseCursors.click
            : MouseCursor.defer,
        child: GestureDetector(
          onTapDown: (_) => setState(() => _isPressed = true),
          onTapUp: (_) {
            setState(() => _isPressed = false);
            widget.onTap?.call();
          },
          onTapCancel: () => setState(() => _isPressed = false),
          child: TweenAnimationBuilder<double>(
            tween: Tween(
              begin: 1.0,
              end: _isPressed
                  ? 0.98
                  : (_isHovered && widget.enableHoverPhysics ? 1.01 : 1.0),
            ),
            duration: const Duration(milliseconds: 250),
            curve: Curves.easeOutQuart,
            builder: (context, scale, child) {
              return Transform.scale(scale: scale, child: child);
            },
            child: container,
          ),
        ),
      );
    }

    return container;
  }
}
