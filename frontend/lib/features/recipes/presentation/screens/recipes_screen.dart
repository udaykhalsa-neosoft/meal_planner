import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:frontend/features/meal_planner/presentation/widgets/share_vibe_dialog.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:loading_animation_widget/loading_animation_widget.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/theme/glass_container.dart';
import '../../../../core/widgets/floating_nav_bar.dart';
import '../../../../core/widgets/neon_button.dart';
import '../../../../core/widgets/animated_gradient_bg.dart';
import '../../../../core/widgets/vibe_modal.dart';
import '../../../../core/widgets/grub_top_bar.dart';
import '../bloc/recipe_bloc.dart';
import '../bloc/recipe_event.dart';
import '../bloc/recipe_state.dart';
import '../../data/models/recipe.dart';
import '../widgets/recipe_form_dialog.dart';
import '../widgets/recipe_detail_dialog.dart';
import '../../../../core/utils/vibe_snackbar.dart';
import '../../../../core/utils/responsive.dart';

class RecipesScreen extends StatefulWidget {
  final bool autoShowAdd;
  const RecipesScreen({super.key, this.autoShowAdd = false});
  @override
  State<RecipesScreen> createState() => _RecipesScreenState();
}

class _RecipesScreenState extends State<RecipesScreen> {
  final _searchController = TextEditingController();
  String? _selectedTag;

  final List<String> _commonTags = [
    'All',
    'Breakfast',
    'Lunch',
    'Dinner',
    'Snack',
    'Vegetarian',
    'Vegan',
    'High Protein',
  ];

  static const Map<String, String> _tagEmojis = {
    'Breakfast': '☀️',
    'Lunch': '🌤️',
    'Dinner': '🌙',
    'Snack': '🍎',
    'Vegetarian': '🥦',
    'Vegan': '🌱',
    'High Protein': '💪',
    'All': '✨',
  };

  static LinearGradient _cardGrad(int idx) {
    const grads = [
      LinearGradient(
        colors: [Color(0xFFFF3366), Color(0xFFFF9933)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
      LinearGradient(
        colors: [Color(0xFF00F0FF), Color(0xFF00E676)],
        begin: Alignment.topRight,
        end: Alignment.bottomLeft,
      ),
      LinearGradient(
        colors: [Color(0xFF7C3AED), Color(0xFFFF3366)],
        begin: Alignment.bottomLeft,
        end: Alignment.topRight,
      ),
      LinearGradient(
        colors: [Color(0xFFFF9933), Color(0xFF00E676)],
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
      ),
      LinearGradient(
        colors: [Color(0xFF00E676), Color(0xFF7C3AED)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
    ];
    return grads[idx % grads.length];
  }

  @override
  void initState() {
    super.initState();
    _loadData();
    if (widget.autoShowAdd) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _showRecipeForm();
      });
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _loadData() {
    context.read<RecipeBloc>().add(
      LoadRecipesRequested(
        query: _searchController.text,
        tags: _selectedTag == 'All' ? null : _selectedTag,
      ),
    );
  }

  void _showRecipeForm([Recipe? recipe]) {
    HapticFeedback.mediumImpact();
    VibeModal.show(
      context: context,
      maxWidth: 600,
      padding: const EdgeInsets.all(24),
      insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      haptic: false, // already fired above
      child: BlocProvider.value(
        value: context.read<RecipeBloc>(),
        child: RecipeFormDialog.content(existingRecipe: recipe),
      ),
    );
  }

  void _confirmDelete(Recipe recipe) {
    HapticFeedback.vibrate();
    VibeModal.show(
      context: context,
      maxWidth: 400,
      haptic: false, // already fired above
      child: _StyledDialogContent(
        title: '💀 Drop Recipe?',
        content: 'Are you sure you want to delete "${recipe.name}" forever?',
        confirmLabel: 'Yeet It',
        confirmGradient: const LinearGradient(
          colors: [Color(0xFFFF2A5F), Color(0xFFFF9933)],
        ),
        onConfirm: () {
          Navigator.pop(context);
          context.read<RecipeBloc>().add(DeleteRecipeRequested(recipe.id));
        },
      ),
    );
  }

  void _shareRecipe(Recipe recipe) async {
    HapticFeedback.mediumImpact();
    final shareUrl = '${Uri.base.origin}/#/share/recipe/${recipe.shareToken}';

    final shareText = StringBuffer();
    shareText.writeln('🔥 Check out this fire recipe: ${recipe.name} 🍳✨');
    shareText.writeln('\n📊 Macros:');
    shareText.writeln('🔥 ${recipe.calories} kcal');
    shareText.writeln('💪 ${recipe.proteinG}g Protein');
    shareText.writeln('🥯 ${recipe.carbsG}g Carbs');
    shareText.writeln('🥑 ${recipe.fatG}g Fat');
    shareText.writeln('\nView it live: $shareUrl');
    shareText.writeln('\nGenerated with GrubPlan ✨');

    VibeModal.show(
      context: context,
      child: ShareVibeDialog.content(
        recipe: recipe,
        shareText: shareText.toString(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isMobile = Responsive.isMobile(context);

    return Scaffold(
      extendBodyBehindAppBar: true,
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
      body: Stack(
        children: [
          AnimatedGradientBg(
            child: Column(
              children: [
                const GrubTopBar(titleText: 'Recipe Vault'),
                Expanded(
                  child: Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: isMobile ? 16 : 24,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 24),
                        // ── Search + Tags ─────────────────────────────────
                        if (isMobile)
                          ..._buildMobileSearchAndTags(context)
                        else
                          _buildDesktopSearchAndTags(context),
                        const SizedBox(height: 32),

                        Expanded(
                          child: BlocConsumer<RecipeBloc, RecipeState>(
                            listener: (context, state) {
                              if (state is RecipeActionSuccess) {
                                HapticFeedback.mediumImpact();
                                VibeSnackbar.show(
                                  context,
                                  message: '✨ ${state.message}',
                                  type: SnackBarType.success,
                                );
                              }
                            },
                            builder: (context, state) {
                              if (state is RecipeLoading) {
                                return Center(
                                  child:
                                      LoadingAnimationWidget.staggeredDotsWave(
                                        color: AppTheme.accent,
                                        size: 50,
                                      ),
                                );
                              }
                              if (state is RecipeError) {
                                return Center(
                                  child: Text(
                                    state.message,
                                    style: const TextStyle(
                                      color: AppTheme.error,
                                    ),
                                  ),
                                );
                              }
                              if (state is RecipeLoaded) {
                                final recipes = state.recipes;
                                if (recipes.isEmpty) {
                                  return _EmptyVibeState(
                                    onAdd: () => _showRecipeForm(),
                                  );
                                }
                                return GridView.builder(
                                  physics: const BouncingScrollPhysics(),
                                  padding: EdgeInsets.only(
                                    bottom: isMobile
                                        ? 160
                                        : 120, // Increased bottom padding
                                  ),
                                  gridDelegate:
                                      SliverGridDelegateWithMaxCrossAxisExtent(
                                        maxCrossAxisExtent: isMobile
                                            ? 340
                                            : 420,
                                        crossAxisSpacing: isMobile ? 16 : 24,
                                        mainAxisSpacing: isMobile ? 16 : 24,
                                        childAspectRatio: 0.75,
                                      ),
                                  itemCount: recipes.length,
                                  itemBuilder: (context, index) {
                                    final recipe = recipes[index];
                                    return _BentoRecipeCard(
                                      recipe: recipe,
                                      gradient: _cardGrad(index),
                                      index: index,
                                      onEdit: () => _showRecipeForm(recipe),
                                      onDelete: () => _confirmDelete(recipe),
                                      onShare: () => _shareRecipe(recipe),
                                    );
                                  },
                                );
                              }
                              return const SizedBox();
                            },
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          const FloatingNavBar(activeRoute: '/recipes'),
        ],
      ),
      floatingActionButton: Padding(
        padding: EdgeInsets.only(
          bottom: isMobile ? 80.0 : 0.0,
        ), // Lift FAB over navbar
        child: NeonButton(
          label: 'Drop New ✨',
          icon: Icons.add_rounded,
          onPressed: () => _showRecipeForm(),
        ).animate().scale(curve: Curves.easeOutQuart).fadeIn(),
      ),
    );
  }

  /// Desktop layout: search bar + tags side-by-side in a Row.
  Widget _buildDesktopSearchAndTags(BuildContext context) {
    return Row(
      children: [
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 320),
          child: _VibeSearchBar(
            controller: _searchController,
            onSubmit: _loadData,
          ),
        ).animate().fadeIn(delay: 100.ms).slideX(begin: -0.05),
        const SizedBox(width: 16),
        Expanded(child: _buildTagChips(context)),
      ],
    );
  }

  /// Mobile layout: search bar full-width on top, tags below.
  List<Widget> _buildMobileSearchAndTags(BuildContext context) {
    return [
      _VibeSearchBar(
        controller: _searchController,
        onSubmit: _loadData,
      ).animate().fadeIn(delay: 100.ms).slideX(begin: -0.05),
      const SizedBox(height: 12),
      _buildTagChips(context),
    ];
  }

  Widget _buildTagChips(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      physics: const BouncingScrollPhysics(),
      clipBehavior: Clip.none,
      child: Row(
        children: _commonTags.asMap().entries.map((e) {
          final tag = e.value;
          final isSelected = tag == 'All'
              ? _selectedTag == null
              : _selectedTag == tag;
          return Padding(
            padding: const EdgeInsets.only(right: 12),
            child:
                _VibeTagChip(
                  label: '${_tagEmojis[tag] ?? ''} $tag',
                  isSelected: isSelected,
                  onTap: () {
                    HapticFeedback.selectionClick();
                    setState(() => _selectedTag = tag == 'All' ? null : tag);
                    _loadData();
                  },
                ).animate().fadeIn(
                  delay: Duration(milliseconds: 100 + (e.key * 30)),
                ),
          );
        }).toList(),
      ),
    );
  }
}

class _VibeSearchBar extends StatelessWidget {
  final TextEditingController controller;
  final VoidCallback onSubmit;
  const _VibeSearchBar({required this.controller, required this.onSubmit});

  @override
  Widget build(BuildContext context) {
    return GlassContainer(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      borderRadius: 100,
      height: 52,
      child: Center(
        child: TextField(
          controller: controller,
          onSubmitted: (_) {
            HapticFeedback.lightImpact();
            onSubmit();
          },
          style: Theme.of(
            context,
          ).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w700),
          decoration: InputDecoration(
            hintText: 'Search...',
            border: InputBorder.none,
            enabledBorder: InputBorder.none,
            focusedBorder: InputBorder.none,
            filled: false,
            isDense: true,
            prefixIcon: const Icon(
              Icons.search_rounded,
              size: 20,
              color: AppTheme.textSecondary,
            ),
            prefixIconConstraints: const BoxConstraints(
              minWidth: 32,
              minHeight: 32,
            ),
            suffixIcon: IconButton(
              splashRadius: 20,
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(),
              icon: Container(
                padding: const EdgeInsets.all(6),
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppTheme.accent,
                ),
                child: const Icon(
                  Icons.arrow_forward_rounded,
                  size: 14,
                  color: Colors.white,
                ),
              ),
              onPressed: () {
                HapticFeedback.lightImpact();
                onSubmit();
              },
            ),
          ),
        ),
      ),
    );
  }
}

class _VibeTagChip extends StatefulWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;
  const _VibeTagChip({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  State<_VibeTagChip> createState() => _VibeTagChipState();
}

class _VibeTagChipState extends State<_VibeTagChip> {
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
        tween: Tween(begin: 1.0, end: _isPressed ? 0.95 : 1.0),
        duration: const Duration(milliseconds: 150),
        curve: Curves.easeOutQuart,
        builder: (context, scale, child) =>
            Transform.scale(scale: scale, child: child),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          decoration: BoxDecoration(
            gradient: widget.isSelected ? AppTheme.primaryGradient : null,
            color: widget.isSelected
                ? null
                : Colors.white.withValues(alpha: 0.5),
            borderRadius: BorderRadius.circular(100),
            border: Border.all(
              color: widget.isSelected ? Colors.transparent : Colors.white,
              width: 1.5,
            ),
            boxShadow: widget.isSelected
                ? [
                    BoxShadow(
                      color: AppTheme.accent.withValues(alpha: 0.2),
                      blurRadius: 15,
                      offset: const Offset(0, 4),
                    ),
                  ]
                : [const BoxShadow(color: Color(0x05000000), blurRadius: 5)],
          ),
          child: Text(
            widget.label,
            style: TextStyle(
              color: widget.isSelected ? Colors.white : AppTheme.textSecondary,
              fontWeight: widget.isSelected ? FontWeight.w800 : FontWeight.w600,
              fontSize: 14,
            ),
          ),
        ),
      ),
    );
  }
}

class _BentoRecipeCard extends StatefulWidget {
  final Recipe recipe;
  final LinearGradient gradient;
  final int index;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final VoidCallback onShare;

  const _BentoRecipeCard({
    required this.recipe,
    required this.gradient,
    required this.index,
    required this.onEdit,
    required this.onDelete,
    required this.onShare,
  });

  @override
  State<_BentoRecipeCard> createState() => _BentoRecipeCardState();
}

class _BentoRecipeCardState extends State<_BentoRecipeCard> {
  bool _hovered = false;

  String _recipeEmoji(Recipe r) {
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
    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      cursor: SystemMouseCursors.grab,
      child: Draggable<Recipe>(
        data: widget.recipe,
        feedback: Material(
          color: Colors.transparent,
          child: Transform.rotate(
            angle: 0.05,
            child: SizedBox(
              width: 200,
              height: 250,
              child: _buildCardContent(isDragging: true),
            ),
          ),
        ),
        childWhenDragging: Opacity(opacity: 0.3, child: _buildCardContent()),
        child:
            AnimatedContainer(
                  duration: const Duration(milliseconds: 250),
                  curve: Curves.easeOutQuart,
                  transform: Matrix4.diagonal3Values(
                    _hovered ? 1.02 : 1.0,
                    _hovered ? 1.02 : 1.0,
                    1.0,
                  ),
                  transformAlignment: Alignment.center,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(AppTheme.bentoRadius),
                    boxShadow: _hovered
                        ? [
                            BoxShadow(
                              color: widget.gradient.colors.first.withValues(
                                alpha: 0.2,
                              ),
                              blurRadius: 20,
                              spreadRadius: -2,
                              offset: const Offset(0, 10),
                            ),
                          ]
                        : AppTheme.bentoShadow,
                  ),
                  child: GestureDetector(
                    onTap: () {
                      HapticFeedback.mediumImpact();
                      VibeModal.show(
                        context: context,
                        maxWidth: 600,
                        padding: EdgeInsets.zero,
                        haptic: false,
                        child: RecipeDetailDialog.content(
                          recipe: widget.recipe,
                        ),
                      );
                    },
                    child: _buildCardContent(),
                  ),
                )
                .animate()
                .fadeIn(
                  delay: Duration(milliseconds: widget.index * 40),
                  duration: 350.ms,
                )
                .scale(
                  begin: const Offset(0.9, 0.9),
                  curve: Curves.easeOutBack,
                ),
      ),
    );
  }

  Widget _buildCardContent({bool isDragging = false}) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(AppTheme.bentoRadius),
      child: Stack(
        fit: StackFit.expand,
        children: [
          Container(decoration: BoxDecoration(gradient: widget.gradient)),
          Opacity(
            opacity: 0.05,
            child: Image.network(
              'https://upload.wikimedia.org/wikipedia/commons/7/76/1k_Dissolve_Noise_Texture.png',
              fit: BoxFit.cover,
            ),
          ),
          Center(
            child:
                Text(
                      _recipeEmoji(widget.recipe),
                      style: TextStyle(fontSize: isDragging ? 60 : 90),
                    )
                    .animate(onPlay: (c) => c.repeat(reverse: true))
                    .moveY(
                      begin: -5,
                      end: 5,
                      duration: 3.seconds,
                      curve: Curves.easeInOut,
                    )
                    .scale(
                      begin: const Offset(0.98, 0.98),
                      end: const Offset(1.02, 1.02),
                      duration: 2.5.seconds,
                    ),
          ),
          if (!isDragging)
            Positioned(
              top: 16,
              left: 16,
              right: 16,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.2),
                      ),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.timer_rounded,
                          color: Colors.white,
                          size: 14,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          '${widget.recipe.prepTimeMinutes}m',
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Row(
                    children: [
                      _GlassIconButton(
                        icon: Icons.edit_rounded,
                        onTap: widget.onEdit,
                      ),
                      const SizedBox(width: 8),
                      _GlassIconButton(
                        icon: Icons.ios_share_rounded,
                        onTap: widget.onShare,
                      ),
                      const SizedBox(width: 8),
                      _GlassIconButton(
                        icon: Icons.delete_rounded,
                        onTap: widget.onDelete,
                        isDestructive: true,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          Positioned(
            bottom: 8,
            left: 8,
            right: 8,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(AppTheme.bentoRadius - 8),
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 15, sigmaY: 15),
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.85),
                    borderRadius: BorderRadius.circular(
                      AppTheme.bentoRadius - 8,
                    ),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.5),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        widget.recipe.name,
                        style: const TextStyle(
                          color: AppTheme.textPrimary,
                          fontWeight: FontWeight.w900,
                          fontSize: 18,
                          height: 1.1,
                          letterSpacing: -0.5,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          const Icon(
                            Icons.local_fire_department_rounded,
                            color: AppTheme.accentAlt,
                            size: 14,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            '${widget.recipe.calories} kcal',
                            style: const TextStyle(
                              color: AppTheme.textSecondary,
                              fontWeight: FontWeight.w700,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      if (widget.recipe.tags.isNotEmpty)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: AppTheme.highlight.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            widget.recipe.tags.first.name,
                            style: const TextStyle(
                              color: AppTheme.highlight,
                              fontSize: 10,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _GlassIconButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  final bool isDestructive;

  const _GlassIconButton({
    required this.icon,
    required this.onTap,
    this.isDestructive = false,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        HapticFeedback.lightImpact();
        onTap();
      },
      child: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: isDestructive
              ? AppTheme.error.withValues(alpha: 0.8)
              : Colors.black.withValues(alpha: 0.2),
          shape: BoxShape.circle,
          border: Border.all(color: Colors.white.withValues(alpha: 0.3)),
        ),
        child: Icon(icon, color: Colors.white, size: 16),
      ),
    );
  }
}

class _EmptyVibeState extends StatelessWidget {
  final VoidCallback onAdd;
  const _EmptyVibeState({required this.onAdd});

  @override
  Widget build(BuildContext context) {
    return Center(
      child:
          Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text('🍽️', style: TextStyle(fontSize: 80))
                      .animate(onPlay: (c) => c.repeat(reverse: true))
                      .moveY(
                        begin: 0,
                        end: -15,
                        duration: 2.seconds,
                        curve: Curves.easeInOutBack,
                      )
                      .rotate(begin: -0.05, end: 0.05, duration: 2.seconds),
                  const SizedBox(height: 24),
                  Text(
                    'The Vault is Empty',
                    style: Theme.of(
                      context,
                    ).textTheme.displayMedium?.copyWith(fontSize: 28),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Time to cook up something fire 🔥',
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      color: AppTheme.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 32),
                  NeonButton(
                    label: 'Start Cooking',
                    icon: Icons.add_circle_rounded,
                    onPressed: onAdd,
                  ),
                ],
              )
              .animate()
              .fadeIn(duration: 400.ms)
              .scale(begin: const Offset(0.9, 0.9), curve: Curves.easeOutBack),
    );
  }
}

class _StyledDialogContent extends StatelessWidget {
  final String title;
  final String content;
  final String confirmLabel;
  final LinearGradient confirmGradient;
  final VoidCallback onConfirm;

  const _StyledDialogContent({
    required this.title,
    required this.content,
    required this.confirmLabel,
    required this.confirmGradient,
    required this.onConfirm,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Text(title, style: Theme.of(context).textTheme.headlineMedium),
        const SizedBox(height: 16),
        Text(
          content,
          style: Theme.of(context).textTheme.bodyLarge,
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 32),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text(
                'Nvm, keep it',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: AppTheme.textSecondary,
                ),
              ),
            ),
            const SizedBox(width: 16),
            NeonButton(
              label: confirmLabel,
              gradient: confirmGradient,
              onPressed: onConfirm,
            ),
          ],
        ),
      ],
    );
  }
}
