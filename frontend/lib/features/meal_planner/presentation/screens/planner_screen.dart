import 'dart:ui';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:loading_animation_widget/loading_animation_widget.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/theme/glass_container.dart';
import '../../../../core/widgets/floating_nav_bar.dart';
import '../../../../core/widgets/neon_button.dart';
import '../../../../core/widgets/animated_gradient_bg.dart';
import '../../../../core/widgets/vibe_modal.dart';
import '../../../../core/widgets/grub_top_bar.dart';
import '../bloc/planner_bloc.dart';
import '../../data/models/meal_plan.dart';
import '../../../recipes/data/repositories/recipe_repository.dart';
import '../../../recipes/data/models/recipe.dart';
import '../widgets/recipe_draggable_sidebar.dart';
import '../widgets/share_vibe_dialog.dart';
import '../../../recipes/presentation/widgets/recipe_detail_dialog.dart';
import '../../../../core/utils/vibe_snackbar.dart';
import '../../../../core/utils/responsive.dart';

class PlannerScreen extends StatefulWidget {
  const PlannerScreen({super.key});

  @override
  State<PlannerScreen> createState() => _PlannerScreenState();
}

class _PlannerScreenState extends State<PlannerScreen> {
  int? _hoveredDayIndex;
  late int _sundayQuoteIndex;
  bool _isDragging = false;

  void _onDragStarted() {
    setState(() => _isDragging = true);
  }

  void _onDragEnded() {
    setState(() => _isDragging = false);
  }

  @override
  void initState() {
    super.initState();
    _sundayQuoteIndex = Random().nextInt(_sundayQuotes.length);
    context.read<PlannerBloc>().add(LoadPlansRequested());
  }

  void _shuffleQuote() {
    setState(() {
      int newIndex;
      do {
        newIndex = Random().nextInt(_sundayQuotes.length);
      } while (newIndex == _sundayQuoteIndex && _sundayQuotes.length > 1);
      _sundayQuoteIndex = newIndex;
    });
    HapticFeedback.lightImpact();
  }

  void _setHoveredDay(int? index) {
    if (_hoveredDayIndex != index) {
      setState(() => _hoveredDayIndex = index);
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<PlannerBloc, PlannerState>(
      listener: (context, state) {
        if (state is PlannerLoggedOut) {
          context.go('/login');
        } else if (state is PlannerActionSuccess) {
          HapticFeedback.mediumImpact();
          VibeSnackbar.show(
            context,
            message: '✨ ${state.message}',
            type: SnackBarType.success,
          );
        } else if (state is PlannerError) {
          HapticFeedback.vibrate();
          VibeSnackbar.show(
            context,
            message: '💀 ${state.message}',
            type: SnackBarType.error,
          );
        }
      },
      child: Scaffold(
        extendBodyBehindAppBar: true,
        body: Stack(
          children: [
            AnimatedGradientBg(
              child: Column(
                children: [
                  BlocBuilder<PlannerBloc, PlannerState>(
                    buildWhen: (prev, cur) => cur is PlannerLoaded,
                    builder: (context, state) {
                      if (state is! PlannerLoaded) {
                        return const SizedBox.shrink();
                      }
                      final isMobile = Responsive.isMobile(context);
                      return ImageFiltered(
                        imageFilter: ImageFilter.blur(
                          sigmaX: _hoveredDayIndex != null ? 4 : 0,
                          sigmaY: _hoveredDayIndex != null ? 4 : 0,
                        ),
                        child: GrubTopBar(
                          middle: _buildWeekNavigation(context, state),
                          actions: isMobile
                              ? null
                              : [
                                  _VibeActionPill(
                                    icon: Icons.copy_all_rounded,
                                    label: 'Clone',
                                    onTap: () => _showCopyWeekDialog(
                                      context,
                                      state.currentWeekDate,
                                    ),
                                  ),
                                  _VibeActionPill(
                                    icon: Icons.ios_share_rounded,
                                    label: 'Share',
                                    onTap: () =>
                                        _shareLink(context, state.currentPlan),
                                  ),
                                  _VibeActionPill(
                                    icon: Icons.auto_graph_rounded,
                                    label: 'Macros',
                                    onTap: () {
                                      HapticFeedback.selectionClick();
                                      _showMacrosDialog(
                                        context,
                                        state.currentPlan.items,
                                        state.weeklyNutrition ?? {},
                                      );
                                    },
                                  ),
                                ],
                          popupMenuActions: isMobile
                              ? [
                                  PopupMenuItem(
                                    value: () => _showCopyWeekDialog(
                                      context,
                                      state.currentWeekDate,
                                    ),
                                    child: const Row(
                                      children: [
                                        Icon(Icons.copy_all_rounded, size: 20),
                                        SizedBox(width: 12),
                                        Text('Clone Week'),
                                      ],
                                    ),
                                  ),
                                  PopupMenuItem(
                                    value: () =>
                                        _shareLink(context, state.currentPlan),
                                    child: const Row(
                                      children: [
                                        Icon(Icons.ios_share_rounded, size: 20),
                                        SizedBox(width: 12),
                                        Text('Share Plan'),
                                      ],
                                    ),
                                  ),
                                  PopupMenuItem(
                                    value: () => _showMacrosDialog(
                                      context,
                                      state.currentPlan.items,
                                      state.weeklyNutrition ?? {},
                                    ),
                                    child: const Row(
                                      children: [
                                        Icon(
                                          Icons.auto_graph_rounded,
                                          size: 20,
                                        ),
                                        SizedBox(width: 12),
                                        Text('View Macros'),
                                      ],
                                    ),
                                  ),
                                ]
                              : null,
                        ),
                      );
                    },
                  ),
                  Expanded(
                    child: BlocBuilder<PlannerBloc, PlannerState>(
                      buildWhen: (prev, cur) =>
                          cur is PlannerLoading ||
                          cur is PlannerLoaded ||
                          cur is PlannerInitial,
                      builder: (context, state) {
                        if (state is PlannerLoading ||
                            state is PlannerInitial) {
                          return Center(
                            child: LoadingAnimationWidget.staggeredDotsWave(
                              color: AppTheme.accent,
                              size: 50,
                            ),
                          );
                        }

                        if (state is PlannerLoaded) {
                          return _buildPlannerContent(context, state);
                        }

                        return const Center(
                          child: Text(
                            'Loading vibes...',
                            style: TextStyle(color: AppTheme.textSecondary),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
            const FloatingNavBar(activeRoute: '/planner'),
          ],
        ),
      ),
    );
  }

  Widget _buildPlannerContent(BuildContext context, PlannerLoaded state) {
    final plan = state.currentPlan;
    final weekDate = state.currentWeekDate;

    return LayoutBuilder(
      builder: (context, constraints) {
        final isMobile = constraints.maxWidth < 1100;
        if (isMobile) {
          return _buildMobileLayout(context, plan, weekDate, _isDragging);
        }

        // Desktop Layout
        return Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SizedBox(
              width: 320,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(24, 16, 8, 100),
                child: ImageFiltered(
                  imageFilter: ImageFilter.blur(
                    sigmaX: _hoveredDayIndex != null ? 5 : 0,
                    sigmaY: _hoveredDayIndex != null ? 5 : 0,
                  ),
                  child: RecipeDraggableSidebar(
                    onDragStarted: _onDragStarted,
                    onDragEnd: () {
                      _setHoveredDay(null);
                      _onDragEnded();
                    },
                  ),
                ),
              ),
            ).animate().fadeIn(delay: 100.ms).slideX(begin: -0.05),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(8, 16, 24, 100),
                child: _buildDesktopGrid(
                  context,
                  plan,
                  weekDate,
                  _hoveredDayIndex,
                  _setHoveredDay,
                  _isDragging,
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildWeekNavigation(BuildContext context, PlannerLoaded state) {
    final isMobile = Responsive.isMobile(context);
    return GlassContainer(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      borderRadius: 100,
      customBg: Colors.white.withValues(alpha: 0.3),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _NavArrow(
            icon: Icons.chevron_left_rounded,
            onTap: () {
              HapticFeedback.lightImpact();
              context.read<PlannerBloc>().add(const NavigateWeek(-1));
            },
          ),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: isMobile ? 8 : 16),
            child: isMobile
                ? Text(
                    state.currentWeekDate,
                    style: const TextStyle(
                      color: AppTheme.textPrimary,
                      fontWeight: FontWeight.w900,
                      fontSize: 14,
                    ),
                  )
                : ShaderMask(
                    shaderCallback: (bounds) =>
                        AppTheme.energeticGradient.createShader(bounds),
                    child: Text(
                      'Week of ${state.currentWeekDate}',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.w900,
                        fontSize: 18,
                      ),
                    ),
                  ),
          ),
          _NavArrow(
            icon: Icons.chevron_right_rounded,
            onTap: () {
              HapticFeedback.lightImpact();
              context.read<PlannerBloc>().add(const NavigateWeek(1));
            },
          ),
        ],
      ),
    );
  }

  static const _sundayQuotes = [
    'Sunday: Official sponsor of "I\'ll start my diet tomorrow." 🤡',
    'Sundays are for pancakes and poor life choices. 🥞🥴',
    'Sunday checklist: Do nothing. (Check!) ✅',
    'Sunday is the day the "I\'ll do it this weekend" lie finally dies. 💀',
    'Brunch: The only reason I\'m out of bed before noon. 🥂🥓',
    'I\'m not lazy, I\'m just in energy-saving mode for Monday. 🔋😴',
    'Sunday Scaries? I prefer Sunday Snacks. 🍿🍕',
    'Sunday: 10% chores, 90% staring at the fridge. 🧊👀',
    'If Sunday had a flavor, it would be cold pizza and zero regrets. 🍕✨',
    'Current status: Horizontal. Don\'t @ me. 🛌💤',
    'Sunday is for "Add to Cart" and "Remove from Reality." 🛒🌌',
    'My Sunday plans? Nap, snack, repeat. It\'s called balance. 🥨🧘‍♂️',
    'Is it really Sunday if you don\'t spend 3 hours deciding what to eat? 🤔🌯',
    'Coffee in one hand, zero productivity in the other. ☕🤷‍♂️',
    'The only marathon I’m running today is on Netflix. 📺🏃‍♀️',
    'I followed my heart and it led me back to bed. 💓💤',
    'Sunday: A day to refuel your soul and your stomach. Mostly stomach. 🍟',
    'I’m on a seafood diet. I see Sunday brunch, I eat it. 🦞🥂',
    'Sunday morning: "I\'ll be productive!" Sunday afternoon: "LOL." 🤡',
    'Sundays: Because Monday is coming and we need a head start on avoiding it. 🏃‍♂️💨',
  ];

  Widget _buildDesktopGrid(
    BuildContext context,
    MealPlan plan,
    String weekDate,
    int? hoveredIndex,
    ValueChanged<int?> onHoverChanged,
    bool isDragging,
  ) {
    final sundayQuote = _sundayQuotes[_sundayQuoteIndex % _sundayQuotes.length];

    return Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          flex: 3,
          child: LayoutBuilder(
            builder: (context, constraints) {
              final availableHeight = (constraints.maxHeight - 4).clamp(
                0.0,
                double.infinity,
              );
              double topHeight = availableHeight / 2;
              double bottomHeight = availableHeight / 2;

              if (hoveredIndex != null) {
                if (hoveredIndex < 3) {
                  topHeight = availableHeight * 0.65;
                  bottomHeight = availableHeight * 0.35;
                } else if (hoveredIndex >= 3 && hoveredIndex < 6) {
                  topHeight = availableHeight * 0.35;
                  bottomHeight = availableHeight * 0.65;
                }
              }

              return ClipRect(
                child: Column(
                  children: [
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 350),
                      curve: Curves.easeOutCubic,
                      height: topHeight,
                      child: ClipRect(
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _ExpandableDayCell(
                              dayIndex: 0,
                              plan: plan,
                              weekDate: weekDate,
                              isHoveredDay: hoveredIndex == 0,
                              isBlurry:
                                  hoveredIndex != null && hoveredIndex != 0,
                              isDragging: isDragging,
                              onHoverChanged: onHoverChanged,
                              onAddMeal: (mealType) => _showAddMealDialog(
                                context,
                                plan,
                                0,
                                mealType,
                                weekDate,
                              ),
                            ),
                            _ExpandableDayCell(
                              dayIndex: 1,
                              plan: plan,
                              weekDate: weekDate,
                              isHoveredDay: hoveredIndex == 1,
                              isBlurry:
                                  hoveredIndex != null && hoveredIndex != 1,
                              isDragging: isDragging,
                              onHoverChanged: onHoverChanged,
                              onAddMeal: (mealType) => _showAddMealDialog(
                                context,
                                plan,
                                1,
                                mealType,
                                weekDate,
                              ),
                            ),
                            _ExpandableDayCell(
                              dayIndex: 2,
                              plan: plan,
                              weekDate: weekDate,
                              isHoveredDay: hoveredIndex == 2,
                              isBlurry:
                                  hoveredIndex != null && hoveredIndex != 2,
                              isDragging: isDragging,
                              onHoverChanged: onHoverChanged,
                              onAddMeal: (mealType) => _showAddMealDialog(
                                context,
                                plan,
                                2,
                                mealType,
                                weekDate,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 4),
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 350),
                      curve: Curves.easeOutCubic,
                      height: bottomHeight,
                      child: ClipRect(
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _ExpandableDayCell(
                              dayIndex: 3,
                              plan: plan,
                              weekDate: weekDate,
                              isHoveredDay: hoveredIndex == 3,
                              isBlurry:
                                  hoveredIndex != null && hoveredIndex != 3,
                              isDragging: isDragging,
                              onHoverChanged: onHoverChanged,
                              onAddMeal: (mealType) => _showAddMealDialog(
                                context,
                                plan,
                                3,
                                mealType,
                                weekDate,
                              ),
                            ),
                            _ExpandableDayCell(
                              dayIndex: 4,
                              plan: plan,
                              weekDate: weekDate,
                              isHoveredDay: hoveredIndex == 4,
                              isBlurry:
                                  hoveredIndex != null && hoveredIndex != 4,
                              isDragging: isDragging,
                              onHoverChanged: onHoverChanged,
                              onAddMeal: (mealType) => _showAddMealDialog(
                                context,
                                plan,
                                4,
                                mealType,
                                weekDate,
                              ),
                            ),
                            _ExpandableDayCell(
                              dayIndex: 5,
                              plan: plan,
                              weekDate: weekDate,
                              isHoveredDay: hoveredIndex == 5,
                              isBlurry:
                                  hoveredIndex != null && hoveredIndex != 5,
                              isDragging: isDragging,
                              onHoverChanged: onHoverChanged,
                              onAddMeal: (mealType) => _showAddMealDialog(
                                context,
                                plan,
                                5,
                                mealType,
                                weekDate,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
        _ExpandableDayCell(
          dayIndex: 6,
          plan: plan,
          weekDate: weekDate,
          isSunday: true,
          isHoveredDay: hoveredIndex == 6,
          isBlurry: hoveredIndex != null && hoveredIndex != 6,
          isDragging: isDragging,
          onHoverChanged: onHoverChanged,
          sundayQuote: sundayQuote,
          onShuffleQuote: _shuffleQuote,
          onAddMeal: (mealType) =>
              _showAddMealDialog(context, plan, 6, mealType, weekDate),
        ),
      ],
    );
  }

  Widget _buildMobileLayout(
    BuildContext context,
    MealPlan plan,
    String weekDate,
    bool isDragging,
  ) {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 800),
        child: SizedBox.expand(
          child: Scrollbar(
            child: ListView.builder(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 160),
              itemCount: 7,
              itemBuilder: (context, dayIndex) => Padding(
                padding: const EdgeInsets.only(bottom: 16),
                child:
                    _DayColumn(
                      dayIndex: dayIndex,
                      plan: plan,
                      weekDate: weekDate,
                      isDragging: isDragging,
                      isMobile: true,
                      onHoverChanged: (_) {},
                      sundayQuote: dayIndex == 6
                          ? _sundayQuotes[_sundayQuoteIndex %
                                _sundayQuotes.length]
                          : null,
                      onShuffleQuote: dayIndex == 6 ? _shuffleQuote : null,
                      onAddMeal: (mealType) => _showAddMealDialog(
                        context,
                        plan,
                        dayIndex,
                        mealType,
                        weekDate,
                      ),
                      onRemove: (itemId) {
                        HapticFeedback.lightImpact();
                        context.read<PlannerBloc>().add(
                          RemoveMealItemRequested(itemId, weekDate),
                        );
                      },
                    ).animate().fadeIn(
                      delay: Duration(milliseconds: dayIndex * 50),
                    ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _showMacrosDialog(
    BuildContext context,
    List<MealPlanItem> items,
    Map<String, dynamic> initialNutrition,
  ) {
    VibeModal.show(
      context: context,
      maxWidth: 800,
      padding: EdgeInsets.zero,
      insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 40),
      child: _NutritionPanel(
        items: items,
        initialNutrition: initialNutrition,
        isModal: true,
      ),
    );
  }

  void _showAddMealDialog(
    BuildContext context,
    MealPlan plan,
    int dayIndex,
    String mealType,
    String weekDate,
  ) async {
    List<Recipe> recipes = [];
    try {
      recipes = await RecipeRepository().getRecipes();
    } catch (_) {}

    if (!context.mounted) return;

    VibeModal.show(
      context: context,
      maxWidth: 500,
      maxHeight: 600,
      padding: const EdgeInsets.all(24),
      insetPadding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Text(
                'Add to ${_dayName(dayIndex)} $mealType',
                style: Theme.of(context).textTheme.headlineMedium,
              ),
              const Spacer(),
              IconButton(
                splashRadius: 24,
                icon: const Icon(Icons.close_rounded),
                onPressed: () => Navigator.pop(context),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Expanded(
            child: recipes.isEmpty
                ? const Center(
                    child: Text('Vault is empty. Create recipes first!'),
                  )
                : ListView.builder(
                    physics: const BouncingScrollPhysics(),
                    itemCount: recipes.length,
                    itemBuilder: (_, i) {
                      final recipe = recipes[i];
                      return Container(
                        margin: const EdgeInsets.only(bottom: 8),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.5),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: Colors.white),
                        ),
                        child: ListTile(
                          leading: const Text(
                            '🍽️',
                            style: TextStyle(fontSize: 24),
                          ),
                          title: Text(
                            recipe.name,
                            style: const TextStyle(fontWeight: FontWeight.w800),
                          ),
                          subtitle: Text(
                            '${recipe.prepTimeMinutes}m · ${recipe.calories} kcal',
                          ),
                          trailing: const Icon(
                            Icons.add_circle_rounded,
                            color: AppTheme.accent,
                          ),
                          onTap: () {
                            HapticFeedback.mediumImpact();
                            Navigator.pop(context);
                            context.read<PlannerBloc>().add(
                              AddMealItemRequested(
                                mealPlanId: plan.id,
                                recipeId: recipe.id,
                                dayOfWeek: dayIndex,
                                mealType: mealType,
                              ),
                            );
                          },
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  void _showCopyWeekDialog(BuildContext context, String targetWeek) {
    final parts = targetWeek.split('-');
    final date = DateTime(
      int.parse(parts[0]),
      int.parse(parts[1]),
      int.parse(parts[2]),
    );
    final prevWeek = date.subtract(const Duration(days: 7));
    final prevWeekStr =
        '${prevWeek.year}-${prevWeek.month.toString().padLeft(2, '0')}-${prevWeek.day.toString().padLeft(2, '0')}';

    VibeModal.show(
      context: context,
      maxWidth: 400,
      insetPadding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text(
            '👯 Clone Week',
            style: TextStyle(fontSize: 28, fontWeight: FontWeight.w900),
          ),
          const SizedBox(height: 16),
          Text(
            'Copy meals from $prevWeekStr to $targetWeek?',
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 16),
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: AppTheme.error.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Text(
              'Warning: This overrides current meals!',
              style: TextStyle(
                color: AppTheme.error,
                fontWeight: FontWeight.bold,
                fontSize: 12,
              ),
            ),
          ),
          const SizedBox(height: 32),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text(
                  'Cancel',
                  style: TextStyle(
                    color: AppTheme.textSecondary,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              NeonButton(
                label: 'Clone It 🧬',
                gradient: AppTheme.liquidGradient,
                onPressed: () {
                  HapticFeedback.heavyImpact();
                  Navigator.pop(context);
                  context.read<PlannerBloc>().add(
                    CopyWeekRequested(prevWeekStr, targetWeek),
                  );
                },
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _shareLink(BuildContext context, MealPlan plan) async {
    HapticFeedback.mediumImpact();
    final shareText = _generateShareText(plan);

    final result = await VibeModal.show<String>(
      context: context,
      haptic: false,
      child: ShareVibeDialog.content(plan: plan, shareText: shareText),
    );

    if (result != null && context.mounted) {
      VibeSnackbar.show(context, message: result, type: SnackBarType.info);
    }
  }

  String _generateShareText(MealPlan plan) {
    final buffer = StringBuffer();
    buffer.writeln('🍳 My Weekly Meal Plan (${plan.weekStartDate}) 🥙\n');

    const days = [
      'Monday',
      'Tuesday',
      'Wednesday',
      'Thursday',
      'Friday',
      'Saturday',
      'Sunday',
    ];
    const mealEmojis = {
      'Breakfast': '🌅',
      'Lunch': '🥪',
      'Dinner': '🌙',
      'Snack': '🥨',
    };

    for (int i = 0; i < 7; i++) {
      final dayItems = plan.items.where((item) => item.dayOfWeek == i).toList();
      if (dayItems.isEmpty) continue;

      buffer.writeln('📅 ${days[i]}');

      const order = ['Breakfast', 'Lunch', 'Dinner', 'Snack'];
      dayItems.sort((a, b) {
        final aIdx = order.indexOf(a.mealType);
        final bIdx = order.indexOf(b.mealType);
        return aIdx.compareTo(bIdx);
      });

      for (final item in dayItems) {
        final emoji = mealEmojis[item.mealType] ?? '🍴';
        buffer.writeln(
          '   $emoji ${item.mealType}: ${item.recipeDetail?.name ?? "Recipe"}',
        );
      }
      buffer.writeln();
    }

    final totalCals = plan.items.fold(
      0,
      (sum, i) => sum + (i.recipeDetail?.calories ?? 0),
    );
    final totalProtein = plan.items.fold(
      0.0,
      (sum, i) => sum + (i.recipeDetail?.proteinG ?? 0),
    );

    buffer.writeln('📊 Weekly Stats:');
    buffer.writeln(
      '🔥 $totalCals kcal | 💪 ${totalProtein.toStringAsFixed(0)}g Protein',
    );

    if (plan.shareToken != null) {
      final shareUrl = '${Uri.base.origin}/#/share/${plan.shareToken}';
      buffer.writeln('\nView it live: $shareUrl');
    }

    buffer.writeln('\nGenerated with GrubPlan ✨');
    return buffer.toString();
  }

  String _dayName(int index) {
    const days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    return days[index % 7];
  }
}

class _NavArrow extends StatefulWidget {
  final IconData icon;
  final VoidCallback onTap;
  const _NavArrow({required this.icon, required this.onTap});

  @override
  State<_NavArrow> createState() => _NavArrowState();
}

class _NavArrowState extends State<_NavArrow> {
  bool _isPressed = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => setState(() => _isPressed = true),
      onTapUp: (_) {
        setState(() => _isPressed = false);
        widget.onTap();
      },
      onTapCancel: () => setState(() => _isPressed = false),
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: 1.0, end: _isPressed ? 0.90 : 1.0),
        duration: const Duration(milliseconds: 150),
        curve: Curves.easeOutQuart,
        builder: (context, scale, child) =>
            Transform.scale(scale: scale, child: child),
        child: Container(
          padding: const EdgeInsets.all(8),
          decoration: const BoxDecoration(
            shape: BoxShape.circle,
            color: Colors.white,
          ),
          child: Icon(widget.icon, color: AppTheme.textPrimary, size: 20),
        ),
      ),
    );
  }
}

class _VibeActionPill extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _VibeActionPill({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isMobile = Responsive.isMobile(context);
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: 250.ms,
        curve: Curves.easeOutCubic,
        padding: isMobile
            ? const EdgeInsets.all(10)
            : const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.5),
          border: Border.all(color: Colors.white, width: 1.5),
          borderRadius: BorderRadius.circular(100),
          boxShadow: const [],
        ),
        child: isMobile
            ? Icon(icon, size: 18, color: AppTheme.textPrimary)
            : Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(icon, size: 18, color: AppTheme.textPrimary),
                  const SizedBox(width: 8),
                  Text(
                    label,
                    style: const TextStyle(
                      fontSize: 14,
                      color: AppTheme.textPrimary,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}

class _SundayCard extends StatelessWidget {
  final MealPlan plan;
  final String weekDate;
  final String quote;
  final void Function(String mealType) onAddMeal;
  final void Function(int itemId) onRemove;
  final ValueChanged<int?> onHoverChanged;
  final VoidCallback? onShuffle;
  final bool isMobile;
  final bool isDragging;

  const _SundayCard({
    required this.plan,
    required this.weekDate,
    required this.quote,
    required this.onAddMeal,
    required this.onRemove,
    required this.onHoverChanged,
    this.isMobile = false,
    this.isDragging = false,
    this.onShuffle,
  });

  static const _mealTypes = [
    ('Breakfast', '🍳'),
    ('Lunch', '🥪'),
    ('Dinner', '🍝'),
    ('Snack', '🥨'),
  ];

  @override
  Widget build(BuildContext context) {
    final dayItems = plan.items.where((i) => i.dayOfWeek == 6).toList();
    final isToday = DateTime.now().weekday == DateTime.sunday;

    final mainContent = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: _mealTypes.map((mt) {
        final (type, emoji) = mt;
        final items = dayItems.where((i) => i.mealType == type).toList();
        final dropZone = Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
          child: _MealDropZone(
            mealType: type,
            emoji: emoji,
            items: items,
            isDragging: isDragging,
            onAdd: () => onAddMeal(type),
            onRemove: onRemove,
            onHoverEnter: () => onHoverChanged(6),
            onRecipeDropped: (recipeId) {
              onHoverChanged(null);
              HapticFeedback.heavyImpact();
              context.read<PlannerBloc>().add(
                AddMealItemRequested(
                  mealPlanId: plan.id,
                  recipeId: recipeId,
                  dayOfWeek: 6,
                  mealType: type,
                ),
              );
            },
          ),
        );
        return isMobile ? dropZone : Expanded(child: dropZone);
      }).toList(),
    );

    return GlassContainer(
      padding: const EdgeInsets.all(16),
      borderRadius: 28,
      customBg: isToday
          ? Colors.white.withValues(alpha: 0.85)
          : AppTheme.glassBg,
      glowColor: isToday
          ? AppTheme.accent
          : AppTheme.highlight.withValues(alpha: 0.4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Column(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [AppTheme.highlight, AppTheme.accent],
                  ),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: const Text(
                  'SUNDAY',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 14,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 1.5,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: AppTheme.highlight.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(100),
                  border: Border.all(
                    color: AppTheme.highlight.withValues(alpha: 0.3),
                    width: 1.5,
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const SizedBox(width: 8),
                    Flexible(
                      child: Text(
                        quote,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: AppTheme.highlight,
                          fontWeight: FontWeight.w800,
                          fontSize: 14,
                          fontStyle: FontStyle.italic,
                        ),
                      ),
                    ),
                    if (onShuffle != null) ...[
                      const SizedBox(width: 8),
                      _QuoteShuffleButton(onTap: onShuffle!),
                    ],
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          isMobile ? mainContent : Expanded(child: mainContent),
          if (dayItems.isNotEmpty) _DailyMacroSummary(items: dayItems),
        ],
      ),
    );
  }
}

class _ExpandableDayCell extends StatelessWidget {
  final int dayIndex;
  final MealPlan plan;
  final String weekDate;
  final Function(String) onAddMeal;
  final bool isSunday;
  final String? sundayQuote;
  final bool isHoveredDay;
  final bool isBlurry;
  final bool isMobile;
  final bool isDragging;
  final ValueChanged<int?> onHoverChanged;
  final VoidCallback? onShuffleQuote;

  const _ExpandableDayCell({
    required this.dayIndex,
    required this.plan,
    required this.weekDate,
    required this.onAddMeal,
    required this.onHoverChanged,
    this.isSunday = false,
    this.isHoveredDay = false,
    this.isBlurry = false,
    this.isMobile = false,
    this.isDragging = false,
    this.sundayQuote,
    this.onShuffleQuote,
  });

  @override
  Widget build(BuildContext context) {
    final dragTarget = DragTarget<Recipe>(
      onWillAcceptWithDetails: (details) {
        onHoverChanged(dayIndex);
        HapticFeedback.heavyImpact();
        return true;
      },
      onAcceptWithDetails: (details) {
        onHoverChanged(null);
      },
      builder: (context, candidateData, rejectedData) {
        return ImageFiltered(
          imageFilter: ImageFilter.blur(
            sigmaX: isBlurry ? 8 : 0,
            sigmaY: isBlurry ? 8 : 0,
          ),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 350),
            curve: Curves.easeOutQuart,
            margin: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(32),
              boxShadow: isHoveredDay
                  ? [
                      BoxShadow(
                        color: AppTheme.accent.withValues(alpha: 0.3),
                        blurRadius: 30,
                        spreadRadius: 5,
                      ),
                    ]
                  : [],
            ),
            child: isSunday
                ? _SundayCard(
                    plan: plan,
                    weekDate: weekDate,
                    quote: sundayQuote ?? '',
                    isDragging: isDragging,
                    isMobile: isMobile,
                    onAddMeal: onAddMeal,
                    onHoverChanged: onHoverChanged,
                    onShuffle: onShuffleQuote,
                    onRemove: (itemId) {
                      HapticFeedback.lightImpact();
                      context.read<PlannerBloc>().add(
                        RemoveMealItemRequested(itemId, weekDate),
                      );
                    },
                  )
                : _DayColumn(
                    dayIndex: dayIndex,
                    plan: plan,
                    weekDate: weekDate,
                    onAddMeal: onAddMeal,
                    isDragging: isDragging,
                    isMobile: isMobile,
                    onHoverChanged: onHoverChanged,
                    onRemove: (itemId) {
                      HapticFeedback.lightImpact();
                      context.read<PlannerBloc>().add(
                        RemoveMealItemRequested(itemId, weekDate),
                      );
                    },
                  ),
          ),
        );
      },
    );

    return isMobile ? dragTarget : Expanded(flex: 1, child: dragTarget);
  }
}

class _DayColumn extends StatelessWidget {
  final int dayIndex;
  final MealPlan plan;
  final String weekDate;
  final void Function(String mealType) onAddMeal;
  final void Function(int itemId) onRemove;
  final ValueChanged<int?> onHoverChanged;
  final String? sundayQuote;
  final VoidCallback? onShuffleQuote;
  final bool isMobile;
  final bool isDragging;

  const _DayColumn({
    required this.dayIndex,
    required this.plan,
    required this.weekDate,
    required this.onAddMeal,
    required this.onRemove,
    required this.onHoverChanged,
    this.sundayQuote,
    this.onShuffleQuote,
    this.isMobile = false,
    this.isDragging = false,
  });

  static const _days = [
    'Monday',
    'Tuesday',
    'Wednesday',
    'Thursday',
    'Friday',
    'Saturday',
    'Sunday',
  ];
  static const _mealTypes = [
    ('Breakfast', '🍳'),
    ('Lunch', '🥪'),
    ('Dinner', '🍝'),
    ('Snack', '🥨'),
  ];

  @override
  Widget build(BuildContext context) {
    final dayItems = plan.items.where((i) => i.dayOfWeek == dayIndex).toList();
    final isToday = DateTime.now().weekday - 1 == dayIndex;
    final isSunday = dayIndex == 6;

    final mainContent = isDragging
        ? Column(
            children: _mealTypes.map((mt) {
              final (type, emoji) = mt;
              final items = dayItems.where((i) => i.mealType == type).toList();
              final dropZone = _MealDropZone(
                mealType: type,
                emoji: emoji,
                items: items,
                isDragging: true,
                onAdd: () => onAddMeal(type),
                onRemove: onRemove,
                onHoverEnter: () => onHoverChanged(dayIndex),
                onRecipeDropped: (recipeId) {
                  onHoverChanged(null);
                  HapticFeedback.heavyImpact();
                  context.read<PlannerBloc>().add(
                    AddMealItemRequested(
                      mealPlanId: plan.id,
                      recipeId: recipeId,
                      dayOfWeek: dayIndex,
                      mealType: type,
                    ),
                  );
                },
              );
              return isMobile ? dropZone : Expanded(child: dropZone);
            }).toList(),
          )
        : (isMobile
              ? Column(
                  children: _mealTypes.map((mt) {
                    final (type, emoji) = mt;
                    final items = dayItems
                        .where((i) => i.mealType == type)
                        .toList();
                    return _MealDropZone(
                      mealType: type,
                      emoji: emoji,
                      items: items,
                      onAdd: () => onAddMeal(type),
                      onRemove: onRemove,
                      onHoverEnter: () => onHoverChanged(dayIndex),
                      onRecipeDropped: (recipeId) {
                        onHoverChanged(null);
                        HapticFeedback.heavyImpact();
                        context.read<PlannerBloc>().add(
                          AddMealItemRequested(
                            mealPlanId: plan.id,
                            recipeId: recipeId,
                            dayOfWeek: dayIndex,
                            mealType: type,
                          ),
                        );
                      },
                    );
                  }).toList(),
                )
              : ListView(
                  physics: const BouncingScrollPhysics(),
                  children: _mealTypes.map((mt) {
                    final (type, emoji) = mt;
                    final items = dayItems
                        .where((i) => i.mealType == type)
                        .toList();
                    return _MealDropZone(
                      mealType: type,
                      emoji: emoji,
                      items: items,
                      onAdd: () => onAddMeal(type),
                      onRemove: onRemove,
                      onHoverEnter: () => onHoverChanged(dayIndex),
                      onRecipeDropped: (recipeId) {
                        onHoverChanged(null);
                        HapticFeedback.heavyImpact();
                        context.read<PlannerBloc>().add(
                          AddMealItemRequested(
                            mealPlanId: plan.id,
                            recipeId: recipeId,
                            dayOfWeek: dayIndex,
                            mealType: type,
                          ),
                        );
                      },
                    );
                  }).toList(),
                ));

    return GlassContainer(
      padding: const EdgeInsets.all(12),
      borderRadius: 28,
      customBg: isToday
          ? Colors.white.withValues(alpha: 0.8)
          : AppTheme.glassBg,
      glowColor: isToday ? AppTheme.accent : null,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Day header
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: isToday ? AppTheme.accent : AppTheme.surfaceVariant,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  _days[dayIndex].substring(0, 3).toUpperCase(),
                  style: TextStyle(
                    color: isToday ? Colors.white : AppTheme.textPrimary,
                    fontSize: 14,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 1.0,
                  ),
                ),
              ],
            ),
          ),
          if (isSunday && sundayQuote != null) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: AppTheme.highlight.withValues(alpha: 0.05),
                borderRadius: BorderRadius.circular(100),
                border: Border.all(
                  color: AppTheme.highlight.withValues(alpha: 0.2),
                ),
              ),
              child: Row(
                children: [
                  const SizedBox(width: 4),
                  Flexible(
                    child: Text(
                      sundayQuote!,
                      style: const TextStyle(
                        color: AppTheme.highlight,
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                  ),
                  if (onShuffleQuote != null) ...[
                    const SizedBox(width: 4),
                    _QuoteShuffleButton(onTap: onShuffleQuote!, size: 18),
                  ],
                ],
              ),
            ),
          ],
          const SizedBox(height: 8),

          // ── MEAL SLOTS ─────────────────────────────────────
          isMobile ? mainContent : Expanded(child: mainContent),

          if (dayItems.isNotEmpty) ...[
            const SizedBox(height: 8),
            _DailyMacroSummary(items: dayItems),
          ],
        ],
      ),
    );
  }
}

class _MealDropZone extends StatefulWidget {
  final String mealType;
  final String emoji;
  final List<MealPlanItem> items;
  final VoidCallback onAdd;
  final void Function(int itemId) onRemove;
  final void Function(int recipeId) onRecipeDropped;
  final VoidCallback onHoverEnter;
  final bool isDragging;

  const _MealDropZone({
    required this.mealType,
    required this.emoji,
    required this.items,
    required this.onAdd,
    required this.onRemove,
    required this.onRecipeDropped,
    required this.onHoverEnter,
    this.isDragging = false,
  });

  @override
  State<_MealDropZone> createState() => _MealDropZoneState();
}

class _MealDropZoneState extends State<_MealDropZone> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    return DragTarget<Recipe>(
      onWillAcceptWithDetails: (_) {
        widget.onHoverEnter();
        return true;
      },
      onAcceptWithDetails: (details) => widget.onRecipeDropped(details.data.id),
      builder: (context, candidateData, rejectedData) {
        final isDragTarget = candidateData.isNotEmpty;

        return AnimatedContainer(
          duration: 250.ms,
          curve: Curves.easeOutCubic,
          margin: EdgeInsets.only(bottom: widget.isDragging ? 4 : 12),
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            color: isDragTarget
                ? AppTheme.accent.withValues(alpha: 0.1)
                : Colors.white.withValues(alpha: 0.4),
            border: Border.all(
              color: isDragTarget ? AppTheme.accent : Colors.white,
              width: isDragTarget ? 2.5 : 1.5,
            ),
            boxShadow: isDragTarget
                ? [
                    BoxShadow(
                      color: AppTheme.accent.withValues(alpha: 0.15),
                      blurRadius: 15,
                      spreadRadius: 2,
                    ),
                  ]
                : [],
          ),
          child: SingleChildScrollView(
            physics: const NeverScrollableScrollPhysics(),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(widget.emoji, style: const TextStyle(fontSize: 16)),
                    const SizedBox(width: 6),
                    Text(
                      widget.mealType.toUpperCase(),
                      style: const TextStyle(
                        fontSize: 10,
                        color: AppTheme.textSecondary,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                ...widget.items.map(
                  (item) => _PlannerRecipeChip(
                    recipe: item.recipeDetail,
                    onRemove: () => widget.onRemove(item.id),
                    isDragging: widget.isDragging,
                  ),
                ),
                if (!widget.isDragging)
                  MouseRegion(
                    cursor: SystemMouseCursors.click,
                    onEnter: (_) => setState(() => _hovered = true),
                    onExit: (_) => setState(() => _hovered = false),
                    child: GestureDetector(
                      onTap: () {
                        HapticFeedback.lightImpact();
                        widget.onAdd();
                      },
                      child: AnimatedContainer(
                        duration: 200.ms,
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        decoration: BoxDecoration(
                          color: _hovered
                              ? AppTheme.textPrimary.withValues(alpha: 0.05)
                              : Colors.transparent,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Center(
                          child: Icon(
                            Icons.add_rounded,
                            size: 20,
                            color: _hovered
                                ? AppTheme.textPrimary
                                : AppTheme.textMuted,
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _PlannerRecipeChip extends StatefulWidget {
  final Recipe? recipe;
  final VoidCallback onRemove;
  final bool isDragging;

  const _PlannerRecipeChip({
    required this.recipe,
    required this.onRemove,
    this.isDragging = false,
  });

  @override
  State<_PlannerRecipeChip> createState() => _PlannerRecipeChipState();
}

class _PlannerRecipeChipState extends State<_PlannerRecipeChip> {
  bool _isHovered = false;

  String _getRecipeEmoji(Recipe? r) {
    if (r == null) return '🍲';
    final tags = r.tags.map((t) => t.name.toLowerCase()).toList();
    if (tags.contains('breakfast')) return '🥞';
    if (tags.contains('lunch')) return '🥪';
    if (tags.contains('dinner')) return '🍝';
    if (tags.contains('vegan')) return '🥑';
    if (tags.contains('snack')) return '🥨';
    return '🍱';
  }

  @override
  Widget build(BuildContext context) {
    final r = widget.recipe;
    return GestureDetector(
      onTap: () {
        if (r != null) {
          HapticFeedback.mediumImpact();
          VibeModal.show(
            context: context,
            maxWidth: 600,
            padding: EdgeInsets.zero,
            child: RecipeDetailDialog.content(recipe: r),
          );
        }
      },
      child: MouseRegion(
        onEnter: (_) => setState(() => _isHovered = true),
        onExit: (_) => setState(() => _isHovered = false),
        cursor: SystemMouseCursors.click,
        child: AnimatedContainer(
          duration: 200.ms,
          margin: const EdgeInsets.only(bottom: 8),
          padding: EdgeInsets.all(widget.isDragging ? 6 : 8),
          decoration: BoxDecoration(
            color: _isHovered
                ? Colors.white.withValues(alpha: 0.95)
                : Colors.white.withValues(alpha: 0.7),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: _isHovered
                  ? AppTheme.accent.withValues(alpha: 0.3)
                  : Colors.white,
              width: 1.5,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: _isHovered ? 0.08 : 0.03),
                blurRadius: _isHovered ? 12 : 4,
                offset: Offset(0, _isHovered ? 4 : 2),
              ),
            ],
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: AppTheme.surfaceVariant.withValues(alpha: 0.5),
                  shape: BoxShape.circle,
                ),
                child: Text(
                  _getRecipeEmoji(r),
                  style: TextStyle(
                    fontSize: widget.isDragging ? 14 : 16,
                    fontFamily: 'NotoColorEmoji',
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      r?.name ?? 'Recipe',
                      style: TextStyle(
                        fontSize: widget.isDragging ? 12 : 13,
                        color: AppTheme.textPrimary,
                        fontWeight: FontWeight.w900,
                        height: 1.1,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    if (r != null && !widget.isDragging) ...[
                      const SizedBox(height: 2),
                      Row(
                        children: [
                          const Icon(
                            Icons.bolt_rounded,
                            size: 10,
                            color: AppTheme.accentAlt,
                          ),
                          const SizedBox(width: 2),
                          Text(
                            '${r.calories} cal',
                            style: TextStyle(
                              fontSize: 10,
                              color: AppTheme.textSecondary.withValues(
                                alpha: 0.8,
                              ),
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(width: 8),
                          const Icon(
                            Icons.timer_rounded,
                            size: 10,
                            color: AppTheme.textMuted,
                          ),
                          const SizedBox(width: 2),
                          Text(
                            '${r.prepTimeMinutes}m',
                            style: TextStyle(
                              fontSize: 10,
                              color: AppTheme.textSecondary.withValues(
                                alpha: 0.8,
                              ),
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
              if (!widget.isDragging) ...[
                const SizedBox(width: 4),
                GestureDetector(
                  onTap: widget.onRemove,
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: AppTheme.error.withValues(alpha: 0.05),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.close_rounded,
                      size: 16,
                      color: AppTheme.error,
                    ),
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

class _DailyMacroSummary extends StatelessWidget {
  final List<MealPlanItem> items;
  const _DailyMacroSummary({required this.items});

  @override
  Widget build(BuildContext context) {
    final totalCals = items.fold(
      0,
      (sum, i) => sum + (i.recipeDetail?.calories ?? 0),
    );
    final totalProtein = items.fold(
      0.0,
      (sum, i) => sum + (i.recipeDetail?.proteinG ?? 0),
    );
    final totalCarbs = items.fold(
      0.0,
      (sum, i) => sum + (i.recipeDetail?.carbsG ?? 0),
    );
    final totalFat = items.fold(
      0.0,
      (sum, i) => sum + (i.recipeDetail?.fatG ?? 0),
    );

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _MiniMacro(
                label: 'CAL',
                val: '$totalCals',
                color: AppTheme.accentAlt,
              ),
              _MiniMacro(
                label: 'PRO',
                val: '${totalProtein.toStringAsFixed(0)}g',
                color: AppTheme.highlightAlt,
              ),
              _MiniMacro(
                label: 'CAR',
                val: '${totalCarbs.toStringAsFixed(0)}g',
                color: AppTheme.secondary,
              ),
              _MiniMacro(
                label: 'FAT',
                val: '${totalFat.toStringAsFixed(0)}g',
                color: AppTheme.error,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _MiniMacro extends StatelessWidget {
  final String label;
  final String val;
  final Color color;

  const _MiniMacro({
    required this.label,
    required this.val,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 8,
            fontWeight: FontWeight.w900,
            color: color.withValues(alpha: 0.8),
            letterSpacing: 0.5,
          ),
        ),
        Text(
          val,
          style: const TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w900,
            color: AppTheme.textPrimary,
          ),
        ),
      ],
    );
  }
}

class _NutritionPanel extends StatefulWidget {
  final List<MealPlanItem> items;
  final Map<String, dynamic> initialNutrition;
  final bool isModal;
  const _NutritionPanel({
    required this.items,
    required this.initialNutrition,
    this.isModal = false,
  });

  @override
  State<_NutritionPanel> createState() => _NutritionPanelState();
}

class _NutritionPanelState extends State<_NutritionPanel> {
  late Set<int> selectedDays;
  late Set<String> selectedMealTypes;

  static const _days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
  static const _mealTypes = ['Breakfast', 'Lunch', 'Dinner', 'Snack'];

  @override
  void initState() {
    super.initState();
    selectedDays = {0, 1, 2, 3, 4, 5, 6};
    selectedMealTypes = _mealTypes.toSet();
  }

  Map<String, dynamic> _calculateFilteredMacros() {
    final filteredItems = widget.items.where((item) {
      return selectedDays.contains(item.dayOfWeek) &&
          selectedMealTypes.contains(item.mealType);
    }).toList();

    double cals = 0;
    double protein = 0;
    double carbs = 0;
    double fat = 0;

    for (final item in filteredItems) {
      if (item.recipeDetail != null) {
        cals += item.recipeDetail!.calories;
        protein += item.recipeDetail!.proteinG;
        carbs += item.recipeDetail!.carbsG;
        fat += item.recipeDetail!.fatG;
      }
    }

    return {
      'calories': cals.toInt(),
      'protein': protein,
      'carbs': carbs,
      'fat': fat,
      'count': filteredItems.length,
    };
  }

  @override
  Widget build(BuildContext context) {
    final filtered = _calculateFilteredMacros();

    return Padding(
      padding: widget.isModal
          ? EdgeInsets.zero
          : const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
      child: GlassContainer(
        padding: const EdgeInsets.all(24),
        borderRadius: 32,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: AppTheme.highlight.withValues(alpha: 0.1),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.electric_bolt_rounded,
                      color: AppTheme.highlight,
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 12),
                  const Text(
                    'Insights Vault',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900),
                  ),
                  const Spacer(),
                  if (widget.isModal)
                    IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(Icons.close_rounded),
                      style: IconButton.styleFrom(
                        backgroundColor: Colors.black.withValues(alpha: 0.05),
                      ),
                    )
                  else
                    Text(
                      '${filtered['count']} recipes selected',
                      style: const TextStyle(
                        color: AppTheme.textMuted,
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 20),
              LayoutBuilder(
                builder: (context, constraints) {
                  final isWide = constraints.maxWidth > 600;

                  final dayFilter = Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'FILTER DAYS',
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w900,
                          color: AppTheme.textMuted,
                          letterSpacing: 1.0,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: List.generate(7, (index) {
                          final isSelected = selectedDays.contains(index);
                          return _FilterChip(
                            label: _days[index],
                            isSelected: isSelected,
                            onTap: () {
                              setState(() {
                                if (isSelected) {
                                  if (selectedDays.length > 1) {
                                    selectedDays.remove(index);
                                  }
                                } else {
                                  selectedDays.add(index);
                                }
                              });
                            },
                          );
                        }),
                      ),
                    ],
                  );

                  final mealFilter = Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'FILTER MEALS',
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w900,
                          color: AppTheme.textMuted,
                          letterSpacing: 1.0,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: _mealTypes.map((type) {
                          final isSelected = selectedMealTypes.contains(type);
                          return _FilterChip(
                            label: type,
                            isSelected: isSelected,
                            onTap: () {
                              setState(() {
                                if (isSelected) {
                                  if (selectedMealTypes.length > 1) {
                                    selectedMealTypes.remove(type);
                                  }
                                } else {
                                  selectedMealTypes.add(type);
                                }
                              });
                            },
                          );
                        }).toList(),
                      ),
                    ],
                  );

                  if (isWide) {
                    return Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(child: dayFilter),
                        const SizedBox(width: 24),
                        Expanded(child: mealFilter),
                      ],
                    );
                  } else {
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        dayFilter,
                        const SizedBox(height: 20),
                        mealFilter,
                      ],
                    );
                  }
                },
              ),
              const SizedBox(height: 24),
              Row(
                children: [
                  _NutrientMacro(
                    label: 'Calories',
                    val: '${filtered['calories']}',
                    unit: 'kcal',
                    color: AppTheme.accentAlt,
                  ),
                  _NutrientMacro(
                    label: 'Protein',
                    val: (filtered['protein'] as double).toStringAsFixed(0),
                    unit: 'g',
                    color: AppTheme.highlightAlt,
                  ),
                  _NutrientMacro(
                    label: 'Carbs',
                    val: (filtered['carbs'] as double).toStringAsFixed(0),
                    unit: 'g',
                    color: AppTheme.secondary,
                  ),
                  _NutrientMacro(
                    label: 'Fat',
                    val: (filtered['fat'] as double).toStringAsFixed(0),
                    unit: 'g',
                    color: AppTheme.error,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _FilterChip({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        HapticFeedback.selectionClick();
        onTap();
      },
      child: AnimatedContainer(
        duration: 200.ms,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: isSelected
              ? AppTheme.accent
              : Colors.white.withValues(alpha: 0.4),
          borderRadius: BorderRadius.circular(100),
          border: Border.all(
            color: isSelected
                ? AppTheme.accent
                : AppTheme.textMuted.withValues(alpha: 0.2),
          ),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: AppTheme.accent.withValues(alpha: 0.2),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ]
              : [],
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w800,
            color: isSelected ? Colors.white : AppTheme.textPrimary,
          ),
        ),
      ),
    );
  }
}

class _NutrientMacro extends StatelessWidget {
  final String label;
  final String val;
  final String unit;
  final Color color;

  const _NutrientMacro({
    required this.label,
    required this.val,
    required this.unit,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 6),
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: color.withValues(alpha: 0.2)),
        ),
        child: Column(
          children: [
            Text(
              label.toUpperCase(),
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w900,
                color: color,
                letterSpacing: 0.5,
              ),
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  val,
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w900,
                    color: AppTheme.textPrimary,
                    height: 1.0,
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.only(bottom: 2, left: 2),
                  child: Text(
                    unit,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.textSecondary,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _QuoteShuffleButton extends StatefulWidget {
  final VoidCallback onTap;
  final double size;
  const _QuoteShuffleButton({required this.onTap, this.size = 22});

  @override
  State<_QuoteShuffleButton> createState() => _QuoteShuffleButtonState();
}

class _QuoteShuffleButtonState extends State<_QuoteShuffleButton>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: () {
          _controller.forward(from: 0);
          widget.onTap();
        },
        child: RotationTransition(
          turns: _controller,
          child: Container(
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: AppTheme.highlight.withValues(alpha: 0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.refresh_rounded,
              size: widget.size - 8,
              color: AppTheme.highlight,
            ),
          ),
        ),
      ),
    );
  }
}
