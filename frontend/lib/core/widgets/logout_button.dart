import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../theme/app_theme.dart';

class LogoutButton extends StatefulWidget {
  final bool compact;
  const LogoutButton({super.key, this.compact = false});

  @override
  State<LogoutButton> createState() => _LogoutButtonState();
}

class _LogoutButtonState extends State<LogoutButton> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        onTap: () async {
          final prefs = await SharedPreferences.getInstance();
          await prefs.remove('jwt_token');
          if (context.mounted) {
            context.go('/login');
          }
        },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOutCubic,
          padding: EdgeInsets.symmetric(
            horizontal: widget.compact ? 10 : 16,
            vertical: 10,
          ),
          decoration: BoxDecoration(
            color: _hovered
                ? AppTheme.error.withValues(alpha: 0.1)
                : Colors.white.withValues(alpha: 0.5),
            borderRadius: BorderRadius.circular(100),
            border: Border.all(
              color: _hovered
                  ? AppTheme.error.withValues(alpha: 0.4)
                  : Colors.white,
              width: 1.5,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.logout_rounded,
                size: 18,
                color: _hovered ? AppTheme.error : AppTheme.textPrimary,
              ),
              if (!widget.compact) ...[
                const SizedBox(width: 8),
                Text(
                  'Logout',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                    color: _hovered ? AppTheme.error : AppTheme.textPrimary,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
