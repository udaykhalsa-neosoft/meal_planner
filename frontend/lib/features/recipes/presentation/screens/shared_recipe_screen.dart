import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:loading_animation_widget/loading_animation_widget.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/theme/glass_container.dart';
import '../../../../core/widgets/animated_gradient_bg.dart';
import '../../data/models/recipe.dart';
import '../../data/repositories/recipe_repository.dart';

class SharedRecipeScreen extends StatefulWidget {
  final String uuid;
  const SharedRecipeScreen({super.key, required this.uuid});

  @override
  State<SharedRecipeScreen> createState() => _SharedRecipeScreenState();
}

class _SharedRecipeScreenState extends State<SharedRecipeScreen> {
  late Future<Recipe> _recipeFuture;

  @override
  void initState() {
    super.initState();
    _recipeFuture = RecipeRepository().getSharedRecipe(widget.uuid);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: AnimatedGradientBg(
        child: FutureBuilder<Recipe>(
          future: _recipeFuture,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return Center(
                child: LoadingAnimationWidget.staggeredDotsWave(
                  color: AppTheme.accent,
                  size: 50,
                ),
              );
            }

            if (snapshot.hasError) {
              return _buildErrorState();
            }

            if (!snapshot.hasData) {
              return _buildErrorState(message: 'Recipe vibe not found.');
            }

            final recipe = snapshot.data!;
            return _buildRecipeContent(recipe);
          },
        ),
      ),
    );
  }

  Widget _buildErrorState({String message = 'Something went wrong.'}) {
    return Center(
      child: GlassContainer(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('🥣', style: TextStyle(fontSize: 64)),
            const SizedBox(height: 16),
            Text(
              message,
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: AppTheme.textPrimary,
              ),
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () => Navigator.of(context).pop(),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.accent,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: const Text('Back to Home'),
            ),
          ],
        ),
      ),
    ).animate().fadeIn().scale();
  }

  Widget _buildRecipeContent(Recipe recipe) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(24, 60, 24, 40),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 800),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeader(recipe),
              const SizedBox(height: 32),
              _buildStats(recipe),
              const SizedBox(height: 32),
              _buildSectionTitle('INGREDIENTS'),
              const SizedBox(height: 12),
              _buildIngredientsList(recipe),
              const SizedBox(height: 32),
              _buildSectionTitle('INSTRUCTIONS'),
              const SizedBox(height: 12),
              _buildInstructions(recipe),
              const SizedBox(height: 40),
              _buildFooter(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(Recipe recipe) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          decoration: BoxDecoration(
            color: AppTheme.accent.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: AppTheme.accent.withValues(alpha: 0.3)),
          ),
          child: const Text(
            'SHARED RECIPE',
            style: TextStyle(
              color: AppTheme.accent,
              fontWeight: FontWeight.w900,
              letterSpacing: 2,
              fontSize: 10,
            ),
          ),
        ),
        const SizedBox(height: 16),
        Text(
          recipe.name,
          style: const TextStyle(
            fontSize: 40,
            fontWeight: FontWeight.w900,
            height: 1.1,
          ),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          children: recipe.tags.map((t) => Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.5),
              borderRadius: BorderRadius.circular(100),
              border: Border.all(color: Colors.white),
            ),
            child: Text(
              t.name,
              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
            ),
          )).toList(),
        ),
      ],
    ).animate().fadeIn().slideX(begin: -0.1);
  }

  Widget _buildStats(Recipe recipe) {
    return Row(
      children: [
        _StatCard(icon: '🔥', label: '${recipe.calories} kcal', color: Colors.orange),
        const SizedBox(width: 12),
        _StatCard(icon: '⏱️', label: '${recipe.prepTimeMinutes}m', color: Colors.blue),
        const SizedBox(width: 12),
        _StatCard(icon: '💪', label: '${recipe.proteinG.toStringAsFixed(0)}g Protein', color: Colors.green),
      ],
    ).animate().fadeIn(delay: 200.ms);
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(
        fontWeight: FontWeight.w900,
        letterSpacing: 2,
        color: AppTheme.textSecondary,
        fontSize: 14,
      ),
    );
  }

  Widget _buildIngredientsList(Recipe recipe) {
    return GlassContainer(
      padding: const EdgeInsets.all(24),
      child: Column(
        children: recipe.ingredients.map((ing) => Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Row(
            children: [
              const Icon(Icons.circle, size: 8, color: AppTheme.accent),
              const SizedBox(width: 12),
              Text(
                '${ing.quantity} ${ing.unit}',
                style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 16),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  ing.name,
                  style: const TextStyle(fontSize: 16, color: AppTheme.textSecondary),
                ),
              ),
            ],
          ),
        )).toList(),
      ),
    ).animate().fadeIn(delay: 400.ms);
  }

  Widget _buildInstructions(Recipe recipe) {
    return GlassContainer(
      padding: const EdgeInsets.all(24),
      child: Text(
        recipe.instructions,
        style: const TextStyle(fontSize: 16, height: 1.6),
      ),
    ).animate().fadeIn(delay: 600.ms);
  }

  Widget _buildFooter() {
    return Center(
      child: Column(
        children: [
          const Text(
            'Created with GrubPlan ✨',
            style: TextStyle(color: AppTheme.textSecondary),
          ),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: () {},
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.accent,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(100)),
            ),
            child: const Text('JOIN THE KITCHEN VIBE 🍳', style: TextStyle(fontWeight: FontWeight.w900)),
          ),
        ],
      ),
    ).animate().fadeIn(delay: 800.ms);
  }
}

class _StatCard extends StatelessWidget {
  final String icon;
  final String label;
  final Color color;
  const _StatCard({required this.icon, required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GlassContainer(
        padding: const EdgeInsets.symmetric(vertical: 16),
        child: Column(
          children: [
            Text(icon, style: const TextStyle(fontSize: 24)),
            const SizedBox(height: 4),
            Text(
              label,
              style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 14),
            ),
          ],
        ),
      ),
    );
  }
}
