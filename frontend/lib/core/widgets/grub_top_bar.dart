import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../theme/app_theme.dart';
import '../theme/glass_container.dart';
import '../utils/responsive.dart';
import 'logout_button.dart';

class GrubTopBar extends StatelessWidget {
  final Widget? title;
  final String? titleText;
  final String? subtitleText;
  final Widget? leading;
  final Widget? middle;
  final List<Widget>? actions;
  final List<PopupMenuItem<VoidCallback>>? popupMenuActions;
  final bool showLogout;
  final bool showLogo;

  const GrubTopBar({
    super.key,
    this.title,
    this.titleText,
    this.subtitleText,
    this.leading,
    this.middle,
    this.actions,
    this.popupMenuActions,
    this.showLogout = true,
    this.showLogo = true,
  });

  @override
  Widget build(BuildContext context) {
    final isMobile = Responsive.isMobile(context);

    Widget titleWidget = const SizedBox.shrink();
    if (titleText != null || subtitleText != null) {
      titleWidget = Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          if (titleText != null)
            Text(
              titleText!,
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w900,
                height: 1.1,
                fontSize: isMobile ? 16 : 20,
              ),
            ),
          if (subtitleText != null)
            Text(
              subtitleText!,
              style: const TextStyle(
                color: AppTheme.textSecondary,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
        ],
      );
    } else if (title != null) {
      titleWidget = title!;
    }

    return SafeArea(
      bottom: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
        child: GlassContainer(
          padding: EdgeInsets.symmetric(
            horizontal: isMobile ? 12 : 20,
            vertical: 12,
          ),
          borderRadius: 24,
          child: Row(
            children: [
              if (leading != null) ...[leading!, const SizedBox(width: 8)],
              if (showLogo) ...[
                _Logo(compact: isMobile),
                if (titleWidget is! SizedBox)
                  SizedBox(width: isMobile ? 8 : 16),
              ],

              if (middle != null) ...[
                if (titleWidget is! SizedBox) titleWidget,
                Expanded(child: Center(child: middle!)),
              ] else ...[
                Expanded(child: titleWidget),
              ],

              if (actions != null && actions!.isNotEmpty)
                ...actions!.map(
                  (a) => Padding(
                    padding: const EdgeInsets.only(left: 8),
                    child: a,
                  ),
                ),

              if (popupMenuActions != null && popupMenuActions!.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(left: 4),
                  child: PopupMenuButton<VoidCallback>(
                    icon: const Icon(
                      Icons.more_vert_rounded,
                      color: AppTheme.textPrimary,
                    ),
                    color: Colors.white.withOpacity(0.95),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    onSelected: (cb) => cb(),
                    itemBuilder: (context) => popupMenuActions!,
                  ),
                ),

              if (showLogout)
                Padding(
                  padding: const EdgeInsets.only(left: 8),
                  child: LogoutButton(compact: isMobile),
                ),
            ],
          ),
        ).animate().fadeIn(duration: 400.ms).slideY(begin: -0.1),
      ),
    );
  }
}

class _Logo extends StatelessWidget {
  final bool compact;

  const _Logo({this.compact = false});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: compact ? 28 : 32,
          height: compact ? 28 : 32,
          decoration: BoxDecoration(
            gradient: AppTheme.primaryGradient,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Center(
            child: Text('🍔', style: TextStyle(fontSize: compact ? 15 : 18)),
          ),
        ),
        if (!compact) ...[
          const SizedBox(width: 8),
          ShaderMask(
            shaderCallback: (bounds) =>
                AppTheme.primaryGradient.createShader(bounds),
            child: Text(
              'GrubPlan',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                color: Colors.white,
                fontWeight: FontWeight.w900,
                letterSpacing: -0.5,
              ),
            ),
          ),
        ],
      ],
    );
  }
}
