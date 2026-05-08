import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:loading_animation_widget/loading_animation_widget.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/theme/glass_container.dart';
import '../../../../core/widgets/animated_gradient_bg.dart';
import '../../data/models/meal_plan.dart';
import '../../data/repositories/meal_plan_repository.dart';

class SharedPlanScreen extends StatefulWidget {
  final String uuid;
  const SharedPlanScreen({super.key, required this.uuid});

  @override
  State<SharedPlanScreen> createState() => _SharedPlanScreenState();
}

class _SharedPlanScreenState extends State<SharedPlanScreen> {
  late Future<MealPlan> _planFuture;

  @override
  void initState() {
    super.initState();
    _planFuture = MealPlanRepository().getSharedPlan(widget.uuid);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: AnimatedGradientBg(
        child: FutureBuilder<MealPlan>(
          future: _planFuture,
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
              return _buildErrorState(message: 'Vibe check failed. Plan not found.');
            }

            final plan = snapshot.data!;
            return _buildSharedContent(plan);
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
            const Text('💀', style: TextStyle(fontSize: 64)),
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
              child: const Text('Back to Reality'),
            ),
          ],
        ),
      ),
    ).animate().fadeIn().scale();
  }

  Widget _buildSharedContent(MealPlan plan) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(24, 60, 24, 40),
      child: Column(
        children: [
          _buildHeader(plan),
          const SizedBox(height: 32),
          _buildStats(plan),
          const SizedBox(height: 32),
          ListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: 7,
            itemBuilder: (context, dayIndex) {
              return _buildDayRow(plan, dayIndex);
            },
          ),
          const SizedBox(height: 40),
          _buildFooter(),
        ],
      ),
    );
  }

  Widget _buildHeader(MealPlan plan) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          decoration: BoxDecoration(
            color: AppTheme.accent.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: AppTheme.accent.withValues(alpha: 0.3)),
          ),
          child: const Text(
            'SHARED MEAL PLAN',
            style: TextStyle(
              color: AppTheme.accent,
              fontWeight: FontWeight.w900,
              letterSpacing: 2,
            ),
          ),
        ),
        const SizedBox(height: 16),
        ShaderMask(
          shaderCallback: (bounds) => AppTheme.energeticGradient.createShader(bounds),
          child: Text(
            'Week of ${plan.weekStartDate}',
            style: const TextStyle(
              fontSize: 32,
              fontWeight: FontWeight.w900,
              color: Colors.white,
            ),
          ),
        ),
      ],
    ).animate().fadeIn().slideY(begin: -0.2);
  }

  Widget _buildStats(MealPlan plan) {
    final totalCals = plan.items.fold(0, (sum, i) => sum + (i.recipeDetail?.calories ?? 0));
    final totalProtein = plan.items.fold(0.0, (sum, i) => sum + (i.recipeDetail?.proteinG ?? 0));

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        _StatPill(icon: '🔥', label: '$totalCals kcal'),
        const SizedBox(width: 12),
        _StatPill(icon: '💪', label: '${totalProtein.toStringAsFixed(0)}g Protein'),
      ],
    ).animate().fadeIn(delay: 200.ms);
  }

  Widget _buildDayRow(MealPlan plan, int dayIndex) {
    final dayItems = plan.items.where((i) => i.dayOfWeek == dayIndex).toList();
    if (dayItems.isEmpty) return const SizedBox.shrink();

    final dayName = [
      'Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday'
    ][dayIndex];

    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      child: GlassContainer(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              dayName.toUpperCase(),
              style: const TextStyle(
                fontWeight: FontWeight.w900,
                letterSpacing: 1.5,
                color: AppTheme.textSecondary,
                fontSize: 12,
              ),
            ),
            const SizedBox(height: 12),
            ...dayItems.map((item) => Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: AppTheme.accent.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      item.mealType,
                      style: const TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        color: AppTheme.accent,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      item.recipeDetail?.name ?? 'Recipe',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                  ),
                  Text(
                    '${item.recipeDetail?.calories ?? 0} kcal',
                    style: const TextStyle(
                      color: AppTheme.textSecondary,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            )),
          ],
        ),
      ),
    ).animate().fadeIn(delay: Duration(milliseconds: 300 + (dayIndex * 50))).slideX(begin: 0.1);
  }

  Widget _buildFooter() {
    return Column(
      children: [
        const Text(
          'Want to plan your own vibe?',
          style: TextStyle(color: AppTheme.textSecondary),
        ),
        const SizedBox(height: 16),
        ElevatedButton(
          onPressed: () {}, // Redirect to landing or login
          style: ElevatedButton.styleFrom(
            backgroundColor: AppTheme.accent,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(100)),
          ),
          child: const Text('GET STARTED WITH GRUBPLAN ✨', style: TextStyle(fontWeight: FontWeight.w900)),
        ),
      ],
    ).animate().fadeIn(delay: 800.ms);
  }
}

class _StatPill extends StatelessWidget {
  final String icon;
  final String label;
  const _StatPill({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return GlassContainer(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      borderRadius: 100,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(icon, style: const TextStyle(fontSize: 18)),
          const SizedBox(width: 8),
          Text(
            label,
            style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 14),
          ),
        ],
      ),
    );
  }
}
