import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../theme/app_theme.dart';
import '../theme/glass_container.dart';

enum SnackBarType { success, error, info }

class VibeSnackbar {
  static void show(
    BuildContext context, {
    required String message,
    SnackBarType type = SnackBarType.info,
  }) {
    HapticFeedback.lightImpact();

    final color = switch (type) {
      SnackBarType.success => AppTheme.success,
      SnackBarType.error => AppTheme.error,
      SnackBarType.info => AppTheme.highlight,
    };

    final icon = switch (type) {
      SnackBarType.success => '✨',
      SnackBarType.error => '💀',
      SnackBarType.info => 'ℹ️',
    };

    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
        duration: const Duration(seconds: 4),
        content: RepaintBoundary(
          child: GlassContainer(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
            borderRadius: 24,
            glowColor: color.withValues(alpha: 0.4),
            enableHoverPhysics: false,
            // Using a Row with an icon to make it clearly distinct
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.1),
                    shape: BoxShape.circle,
                  ),
                  child: Text(
                    icon,
                    style: const TextStyle(fontSize: 20),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Text(
                    message,
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                          color: AppTheme.textPrimary,
                          fontWeight: FontWeight.w800,
                          fontSize: 15,
                          letterSpacing: -0.3,
                        ),
                  ),
                ),
              ],
            ),
          ).animate().slideY(begin: 1.0, end: 0, curve: Curves.easeOutBack).fadeIn(),
        ),
      ),
    );
  }
}
