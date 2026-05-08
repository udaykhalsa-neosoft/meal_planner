import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/vibe_modal.dart';
import '../../data/models/recipe.dart';

class RecipeDetailDialog extends StatelessWidget {
  final Recipe recipe;

  const RecipeDetailDialog({super.key, required this.recipe});

  /// Returns just the inner content widget – for embedding inside [VibeModal].
  static Widget content({required Recipe recipe}) {
    return _RecipeDetailContent(recipe: recipe);
  }

  @override
  Widget build(BuildContext context) {
    // Standalone usage: wrap in VibeModal for backward compatibility.
    return VibeModal(
      maxWidth: 600,
      padding: EdgeInsets.zero,
      insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 40),
      child: _RecipeDetailContent(recipe: recipe),
    );
  }
}

class _RecipeDetailContent extends StatelessWidget {
  final Recipe recipe;
  const _RecipeDetailContent({required this.recipe});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        _buildHeader(context),
        Flexible(
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.all(32),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildMacrosGrid(),
                const SizedBox(height: 32),
                _buildSectionTitle('🛒 Ingredients'),
                const SizedBox(height: 12),
                _buildIngredientsList(),
                const SizedBox(height: 32),
                _buildSectionTitle('👨‍🍳 Instructions'),
                const SizedBox(height: 12),
                _buildInstructionsList(),
              ],
            ),
          ),
        ),
        _buildFooter(context),
      ],
    ).animate().scale(
          begin: const Offset(0.8, 0.8),
          duration: 500.ms,
          curve: Curves.elasticOut,
        ).fadeIn(duration: 400.ms);
  }

  Widget _buildHeader(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(32, 32, 20, 24),
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(
            color: AppTheme.textPrimary.withValues(alpha: 0.05),
          ),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  recipe.name,
                  style: const TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.w900,
                    color: AppTheme.textPrimary,
                    height: 1.1,
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    _IconBadge(
                      icon: Icons.timer_rounded,
                      label: '${recipe.prepTimeMinutes} mins',
                      color: AppTheme.accent,
                    ),
                    const SizedBox(width: 12),
                    _IconBadge(
                      icon: Icons.local_fire_department_rounded,
                      label: '${recipe.calories} kcal',
                      color: AppTheme.highlight,
                    ),
                  ],
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: () => Navigator.pop(context),
            icon: const Icon(Icons.close_rounded),
            color: AppTheme.textSecondary,
          ),
        ],
      ),
    );
  }

  Widget _buildMacrosGrid() {
    return Row(
      children: [
        _MacroPill(
          label: 'PROTEIN',
          value: '${recipe.proteinG.toStringAsFixed(1)}g',
          color: AppTheme.accent,
          icon: '🍗',
        ),
        const SizedBox(width: 12),
        _MacroPill(
          label: 'CARBS',
          value: '${recipe.carbsG.toStringAsFixed(1)}g',
          color: AppTheme.accentAlt,
          icon: '🥯',
        ),
        const SizedBox(width: 12),
        _MacroPill(
          label: 'FAT',
          value: '${recipe.fatG.toStringAsFixed(1)}g',
          color: AppTheme.secondary,
          icon: '🥑',
        ),
      ],
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(
        fontSize: 18,
        fontWeight: FontWeight.w900,
        letterSpacing: -0.5,
        color: AppTheme.textPrimary,
      ),
    );
  }

  Widget _buildIngredientsList() {
    return Column(
      children: recipe.ingredients.map((ing) => Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Row(
          children: [
            const Icon(Icons.circle, size: 6, color: AppTheme.accent),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                '${ing.quantity} ${ing.unit} ${ing.name}',
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w500,
                  color: AppTheme.textPrimary,
                ),
              ),
            ),
          ],
        ),
      )).toList(),
    );
  }

  Widget _buildInstructionsList() {
    final steps = recipe.instructions
        .split('\n')
        .where((s) => s.trim().isNotEmpty)
        .toList();
        
    if (steps.isEmpty) {
      return Text(
        recipe.instructions,
        style: const TextStyle(
          fontSize: 15,
          height: 1.5,
          color: AppTheme.textSecondary,
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: steps.asMap().entries.map((e) => Padding(
        padding: const EdgeInsets.only(bottom: 16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 24,
              height: 24,
              decoration: BoxDecoration(
                color: AppTheme.accent.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: Center(
                child: Text(
                  '${e.key + 1}',
                  style: const TextStyle(
                    color: AppTheme.accent,
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                e.value.trim(),
                style: const TextStyle(
                  fontSize: 15,
                  height: 1.5,
                  color: AppTheme.textSecondary,
                ),
              ),
            ),
          ],
        ),
      )).toList(),
    );
  }

  Widget _buildFooter(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppTheme.textPrimary.withValues(alpha: 0.02),
        border: Border(
          top: BorderSide(
            color: AppTheme.textPrimary.withValues(alpha: 0.05),
          ),
        ),
      ),
      child: SizedBox(
        width: double.infinity,
        child: ElevatedButton(
          onPressed: () => Navigator.pop(context),
          style: ElevatedButton.styleFrom(
            backgroundColor: AppTheme.textPrimary,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(vertical: 16),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            elevation: 0,
          ),
          child: const Text(
            'Keep Cooking 🤙',
            style: TextStyle(fontWeight: FontWeight.w900),
          ),
        ),
      ),
    );
  }
}

class _IconBadge extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;

  const _IconBadge({required this.icon, required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: color),
          const SizedBox(width: 6),
          Text(
            label,
            style: TextStyle(
              color: color,
              fontWeight: FontWeight.w800,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }
}

class _MacroPill extends StatelessWidget {
  final String label;
  final String value;
  final Color color;
  final String icon;

  const _MacroPill({
    required this.label,
    required this.value,
    required this.color,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.6),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: Colors.white),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.02),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          children: [
            Text(icon, style: const TextStyle(fontSize: 20)),
            const SizedBox(height: 8),
            Text(
              value,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w900,
                color: color,
              ),
            ),
            Text(
              label,
              style: TextStyle(
                fontSize: 9,
                fontWeight: FontWeight.w900,
                letterSpacing: 1,
                color: AppTheme.textSecondary.withValues(alpha: 0.6),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
