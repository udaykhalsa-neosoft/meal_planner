import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../theme/glass_container.dart';

/// A unified, reusable glassmorphic modal widget for the entire Sunny Kitchen
/// frontend. Encapsulates backdrop blur, elastic entry animation, transparent
/// dialog chrome, constrained width, and GlassContainer styling so that
/// individual call‑sites only need to provide their content.
///
/// Use [VibeModal.show] for the most ergonomic API:
/// ```dart
/// VibeModal.show(
///   context: context,
///   maxWidth: 400,
///   child: MyDialogContent(),
/// );
/// ```
class VibeModal extends StatelessWidget {
  /// The content to render inside the glassmorphic panel.
  final Widget child;

  /// Maximum width of the dialog panel. Defaults to 450.
  final double maxWidth;

  /// Optional maximum height constraint.
  final double? maxHeight;

  /// Padding inside the [GlassContainer]. Defaults to 32 on all sides.
  final EdgeInsetsGeometry padding;

  /// Inset padding between the dialog and screen edges.
  final EdgeInsets insetPadding;

  /// Whether to apply the elastic scale + fade entry animation.
  /// Defaults to true.
  final bool animate;

  /// Whether to include haptic feedback when the modal opens.
  /// Defaults to true.
  final bool haptic;

  const VibeModal({
    super.key,
    required this.child,
    this.maxWidth = 450,
    this.maxHeight,
    this.padding = const EdgeInsets.all(32),
    this.insetPadding = const EdgeInsets.symmetric(horizontal: 24, vertical: 40),
    this.animate = true,
    this.haptic = true,
  });

  // ─────────────────────────────────────────────────────────────────────────
  // Convenience show method
  // ─────────────────────────────────────────────────────────────────────────

  /// Opens a [VibeModal] as a dialog. Returns the result (if any) of the
  /// dialog when it is dismissed.
  ///
  /// All parameters map directly to the [VibeModal] constructor, plus
  /// [barrierDismissible] controls whether tapping outside closes the modal.
  static Future<T?> show<T>({
    required BuildContext context,
    required Widget child,
    double maxWidth = 450,
    double? maxHeight,
    EdgeInsetsGeometry padding = const EdgeInsets.all(32),
    EdgeInsets insetPadding =
        const EdgeInsets.symmetric(horizontal: 24, vertical: 40),
    bool barrierDismissible = true,
    bool animate = true,
    bool haptic = true,
  }) {
    if (haptic) HapticFeedback.lightImpact();

    return showDialog<T>(
      context: context,
      barrierDismissible: barrierDismissible,
      barrierColor: Colors.black26,
      builder: (_) => VibeModal(
        maxWidth: maxWidth,
        maxHeight: maxHeight,
        padding: padding,
        insetPadding: insetPadding,
        animate: animate,
        haptic: false, // already fired above
        child: child,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    Widget dialog = Dialog(
      backgroundColor: Colors.transparent,
      elevation: 0,
      insetPadding: insetPadding,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: maxWidth,
          maxHeight: maxHeight ?? double.infinity,
        ),
        child: GlassContainer(
          padding: padding,
          child: child,
        ),
      ),
    );

    // Elastic entry animation – the signature Sunny Kitchen feel.
    if (animate) {
      dialog = dialog
          .animate()
          .scale(
            begin: const Offset(0.8, 0.8),
            duration: 500.ms,
            curve: Curves.elasticOut,
          )
          .fadeIn(duration: 400.ms);
    }

    // Global backdrop blur – isolates the modal from the background.
    return BackdropFilter(
      filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
      child: dialog,
    );
  }
}
