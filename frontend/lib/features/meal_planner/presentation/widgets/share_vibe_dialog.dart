
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:screenshot/screenshot.dart';
import 'package:share_plus/share_plus.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/vibe_snackbar.dart';
import '../../data/models/meal_plan.dart';
import '../../../recipes/data/models/recipe.dart';

class ShareVibeDialog extends StatefulWidget {
  final MealPlan? plan;
  final Recipe? recipe;
  final String shareText;

  const ShareVibeDialog({
    super.key,
    this.plan,
    this.recipe,
    required this.shareText,
  }) : assert(plan != null || recipe != null, 'Must provide either a plan or a recipe');

  /// Returns the dialog content for embedding inside [VibeModal].
  static Widget content({MealPlan? plan, Recipe? recipe, required String shareText}) {
    return ShareVibeDialog(plan: plan, recipe: recipe, shareText: shareText);
  }

  @override
  State<ShareVibeDialog> createState() => _ShareVibeDialogState();
}

class _ShareVibeDialogState extends State<ShareVibeDialog> {
  final ScreenshotController _screenshotController = ScreenshotController();
  bool _isCapturing = false;

  Future<void> _shareAsImage() async {
    if (_isCapturing) return;
    setState(() => _isCapturing = true);
    HapticFeedback.mediumImpact();

    try {
      final widgetToCapture = widget.plan != null
          ? _VibeCardToCapture(plan: widget.plan!)
          : _RecipeVibeCardToCapture(recipe: widget.recipe!);

      final Uint8List image = await _screenshotController.captureFromWidget(
        Material(
          color: Colors.transparent,
          child: Theme(
            data: Theme.of(context),
            child: widgetToCapture,
          ),
        ),
        delay: const Duration(milliseconds: 200),
        context: context,
      );

      await Share.shareXFiles(
        [
          XFile.fromData(
            image,
            name: 'grubplan_vibe_${DateTime.now().millisecondsSinceEpoch}.png',
            mimeType: 'image/png',
          )
        ],
        text: 'Check out my culinary aesthetic! 🍳✨ #GrubPlan',
      );
    } catch (e) {
      debugPrint('Error sharing image: $e');
      if (mounted) {
        VibeSnackbar.show(
          context,
          message: 'Oops! The vibe check failed 💀. Try again.',
          type: SnackBarType.error,
        );
      }
    } finally {
      if (mounted) setState(() => _isCapturing = false);
    }
  }

  void _copyLink() {
    final token = widget.plan?.shareToken ?? widget.recipe?.shareToken;
    if (token != null) {
      final path = widget.plan != null ? 'share' : 'share/recipe';
      final shareUrl = '${Uri.base.origin}/#/$path/$token';
      Clipboard.setData(ClipboardData(text: shareUrl));
      HapticFeedback.lightImpact();
      Navigator.pop(context);
      VibeSnackbar.show(context, message: 'Link copied! Go drop the vibe 🔗', type: SnackBarType.info);
    }
  }

  void _shareText() {
    Share.share(widget.shareText);
    HapticFeedback.lightImpact();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Text(
          'Spread the Vibe 🚀',
          style: TextStyle(
            fontSize: 28,
            fontWeight: FontWeight.w900,
            color: AppTheme.textPrimary,
          ),
        ),
        const SizedBox(height: 8),
        const Text(
          'Share your culinary aesthetic with the world.',
          textAlign: TextAlign.center,
          style: TextStyle(color: AppTheme.textSecondary),
        ),
        const SizedBox(height: 32),
        _ShareOption(
          icon: Icons.image_rounded,
          label: 'Share as Image',
          subtitle: 'Perfect for Stories & Snaps',
          onTap: _isCapturing ? null : _shareAsImage,
          isLoading: _isCapturing,
          gradient: AppTheme.energeticGradient,
        ),
        const SizedBox(height: 16),
        _ShareOption(
          icon: Icons.link_rounded,
          label: 'Copy Live Link',
          subtitle: 'Public interactive view',
          onTap: _copyLink,
          gradient: AppTheme.liquidGradient,
        ),
        const SizedBox(height: 16),
        _ShareOption(
          icon: Icons.text_snippet_rounded,
          label: 'Share Text Summary',
          subtitle: 'Simple & clean',
          onTap: _shareText,
          gradient: const LinearGradient(
            colors: [AppTheme.accent, AppTheme.secondary],
          ),
        ),
        const SizedBox(height: 32),
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text(
            'Maybe later',
            style: TextStyle(
              color: AppTheme.textSecondary,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ],
    );
  }
}

class _ShareOption extends StatelessWidget {
  final IconData icon;
  final String label;
  final String subtitle;
  final VoidCallback? onTap;
  final bool isLoading;
  final Gradient gradient;

  const _ShareOption({
    required this.icon,
    required this.label,
    required this.subtitle,
    required this.onTap,
    this.isLoading = false,
    required this.gradient,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: Colors.white.withValues(alpha: 0.5)),
            color: Colors.white.withValues(alpha: 0.3),
          ),
          child: Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  gradient: gradient,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: (gradient as LinearGradient).colors.first.withValues(alpha: 0.3),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: isLoading
                    ? const Padding(
                        padding: EdgeInsets.all(12),
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor: AlwaysStoppedAnimation(Colors.white),
                        ),
                      )
                    : Icon(icon, color: Colors.white),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      label,
                      style: const TextStyle(
                        fontWeight: FontWeight.w900,
                        fontSize: 16,
                      ),
                    ),
                    Text(
                      subtitle,
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppTheme.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right_rounded, color: AppTheme.textSecondary),
            ],
          ),
        ),
      ),
    );
  }
}

class _VibeCardToCapture extends StatelessWidget {
  final MealPlan plan;

  const _VibeCardToCapture({required this.plan});

  @override
  Widget build(BuildContext context) {
    // This widget is used only for capturing the screenshot
    return Container(
      width: 400,
      padding: const EdgeInsets.all(32),
      decoration: const BoxDecoration(
        gradient: AppTheme.energeticGradient,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Text('🍳', style: TextStyle(fontSize: 40, fontFamilyFallback: ['NotoColorEmoji'])),
              const SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'GRUBPLAN',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w900,
                      fontSize: 24,
                      letterSpacing: 2,
                      fontFamilyFallback: ['NotoColorEmoji'],
                    ),
                  ),
                  Text(
                    'Week of ${plan.weekStartDate}',
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.8),
                      fontWeight: FontWeight.bold,
                      fontFamilyFallback: ['NotoColorEmoji'],
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 32),
          ...List.generate(7, (index) {
            final items = plan.items.where((i) => i.dayOfWeek == index).toList();
            if (items.isEmpty) return const SizedBox.shrink();
            
            final dayName = ['MON', 'TUE', 'WED', 'THU', 'FRI', 'SAT', 'SUN'][index];
            
            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    width: 40,
                    child: Text(
                      dayName,
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w900,
                        fontSize: 12,
                        fontFamilyFallback: ['NotoColorEmoji'],
                      ),
                    ),
                  ),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: items.map((item) => Text(
                        '• ${item.recipeDetail?.name ?? "Recipe"}',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          fontFamilyFallback: ['NotoColorEmoji'],
                        ),
                      )).toList(),
                    ),
                  ),
                ],
              ),
            );
          }),
          const SizedBox(height: 32),
          const Center(
            child: Text(
              '✨ Generated with Sunny Kitchen Vibes ✨',
              style: TextStyle(
                color: Colors.white,
                fontSize: 10,
                fontStyle: FontStyle.italic,
                fontFamilyFallback: ['NotoColorEmoji'],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
class _RecipeVibeCardToCapture extends StatelessWidget {
  final Recipe recipe;

  const _RecipeVibeCardToCapture({required this.recipe});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 400,
      padding: const EdgeInsets.all(32),
      decoration: const BoxDecoration(
        gradient: AppTheme.liquidGradient,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Text('🔥', style: TextStyle(fontSize: 40, fontFamilyFallback: ['NotoColorEmoji'])),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'RECIPE VIBE',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w900,
                        fontSize: 24,
                        letterSpacing: 2,
                        fontFamilyFallback: ['NotoColorEmoji'],
                      ),
                    ),
                    Text(
                      recipe.name.toUpperCase(),
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.8),
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                        fontFamilyFallback: ['NotoColorEmoji'],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 32),
          _StatRow(icon: '⏱️', label: '${recipe.prepTimeMinutes} mins prep'),
          const SizedBox(height: 12),
          _StatRow(icon: '🥗', label: '${recipe.calories} kcal'),
          const SizedBox(height: 12),
          _StatRow(icon: '💪', label: '${recipe.proteinG}g protein'),
          const SizedBox(height: 32),
          const Text(
            'INGREDIENTS',
            style: TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w900,
              fontSize: 12,
              letterSpacing: 1.5,
              fontFamilyFallback: ['NotoColorEmoji'],
            ),
          ),
          const SizedBox(height: 8),
          ...recipe.ingredients.take(5).map((ing) => Padding(
            padding: const EdgeInsets.only(bottom: 4),
            child: Text(
              '• ${ing.quantity} ${ing.unit} ${ing.name}',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 14,
                fontFamilyFallback: ['NotoColorEmoji'],
              ),
            ),
          )),
          if (recipe.ingredients.length > 5)
            const Text(
              '• ...and more',
              style: TextStyle(
                color: Colors.white,
                fontSize: 14,
                fontStyle: FontStyle.italic,
                fontFamilyFallback: ['NotoColorEmoji'],
              ),
            ),
          const SizedBox(height: 32),
          const Center(
            child: Text(
              '✨ Generated with Sunny Kitchen Vibes ✨',
              style: TextStyle(
                color: Colors.white,
                fontSize: 10,
                fontStyle: FontStyle.italic,
                fontFamilyFallback: ['NotoColorEmoji'],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _StatRow extends StatelessWidget {
  final String icon;
  final String label;
  const _StatRow({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Text(icon, style: const TextStyle(fontSize: 18)),
        const SizedBox(width: 12),
        Text(
          label,
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w600,
            fontSize: 16,
            fontFamilyFallback: ['NotoColorEmoji'],
          ),
        ),
      ],
    );
  }
}
