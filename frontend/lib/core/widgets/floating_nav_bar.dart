import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'dart:ui';
import '../theme/app_theme.dart';
import '../utils/responsive.dart';

class FloatingNavBar extends StatelessWidget {
  final String activeRoute;

  const FloatingNavBar({super.key, required this.activeRoute});

  @override
  Widget build(BuildContext context) {
    final mobile = Responsive.isMobile(context);
    return Align(
      alignment: Alignment.bottomCenter,
      child: SafeArea(
        child: Container(
          margin: const EdgeInsets.only(bottom: 24),
          decoration: BoxDecoration(
            color: AppTheme.glassBg,
            borderRadius: BorderRadius.circular(100),
            border: Border.all(color: AppTheme.glassBorder, width: 1.5),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.1),
                blurRadius: 30,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(100),
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _NavPill(
                      label: '🗓️ Planner',
                      shortLabel: '🗓️',
                      route: '/planner',
                      isActive: activeRoute == '/planner',
                      compact: mobile,
                    ),
                    const SizedBox(width: 8),
                    _NavPill(
                      label: '📖 Recipes',
                      shortLabel: '📖',
                      route: '/recipes',
                      isActive: activeRoute == '/recipes',
                      compact: mobile,
                    ),
                    const SizedBox(width: 8),
                    _NavPill(
                      label: '🛒 Grocery List',
                      shortLabel: '🛒',
                      route: '/list',
                      isActive: activeRoute.startsWith('/list'),
                      compact: mobile,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _NavPill extends StatefulWidget {
  final String label;
  final String shortLabel;
  final String route;
  final bool isActive;

  /// When [compact] is true, inactive pills show only the [shortLabel].
  final bool compact;

  const _NavPill({
    required this.label,
    required this.shortLabel,
    required this.route,
    required this.isActive,
    this.compact = false,
  });

  @override
  State<_NavPill> createState() => _NavPillState();
}

class _NavPillState extends State<_NavPill> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    // On compact (mobile) mode: inactive pills show only the emoji/icon
    final showFullLabel = widget.isActive || !widget.compact;

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        onTap: () {
          if (!widget.isActive) {
            HapticFeedback.mediumImpact();
            context.go(widget.route);
          }
        },
        child: TweenAnimationBuilder<double>(
          tween: Tween(begin: 1.0, end: widget.isActive ? 1.1 : 1.0),
          duration: const Duration(milliseconds: 400),
          curve: Curves.elasticOut,
          builder: (context, scale, child) => Transform.scale(
            scale: scale,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              curve: Curves.easeOutQuart,
              padding: EdgeInsets.symmetric(
                horizontal: showFullLabel ? 20 : 14,
                vertical: 12,
              ),
              decoration: BoxDecoration(
                color: widget.isActive
                    ? AppTheme.textPrimary
                    : _hovered
                    ? AppTheme.surfaceVariant
                    : Colors.transparent,
                borderRadius: BorderRadius.circular(100),
                boxShadow: widget.isActive
                    ? [
                        BoxShadow(
                          color: AppTheme.textPrimary.withValues(alpha: 0.2),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ]
                    : [],
              ),
              child: child,
            ),
          ),
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 200),
            child: Text(
              showFullLabel ? widget.label : widget.shortLabel,
              key: ValueKey(showFullLabel),
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: widget.isActive ? Colors.white : AppTheme.textSecondary,
                fontWeight:
                    widget.isActive ? FontWeight.w800 : FontWeight.w600,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
