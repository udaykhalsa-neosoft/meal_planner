import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
import 'package:loading_animation_widget/loading_animation_widget.dart';
import 'dart:ui';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/theme/glass_container.dart';
import '../../../recipes/presentation/bloc/recipe_bloc.dart';
import '../../../recipes/presentation/bloc/recipe_event.dart';
import '../../../recipes/presentation/bloc/recipe_state.dart';
import '../../../recipes/data/models/recipe.dart';

class RecipeDraggableSidebar extends StatefulWidget {
  final VoidCallback? onDragEnd;
  final VoidCallback? onDragStarted;
  const RecipeDraggableSidebar({super.key, this.onDragEnd, this.onDragStarted});

  @override
  State<RecipeDraggableSidebar> createState() => _RecipeDraggableSidebarState();
}

class _RecipeDraggableSidebarState extends State<RecipeDraggableSidebar> {
  final _searchController = TextEditingController();
  String? _currentSort;

  @override
  void initState() {
    super.initState();
    _loadRecipes();
  }

  void _loadRecipes() {
    context.read<RecipeBloc>().add(
      LoadRecipesRequested(query: _searchController.text, sort: _currentSort),
    );
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GlassContainer(
      padding: const EdgeInsets.all(20),
      borderRadius: 32,
      customBg: Colors.white.withValues(alpha: 0.3),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppTheme.highlightAlt.withValues(alpha: 0.2),
                  shape: BoxShape.circle,
                ),
                child: const Text('🎯', style: TextStyle(fontSize: 18)),
              ),
              const SizedBox(width: 12),
              const Text(
                'Drag & Drop',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900),
              ),
              const Spacer(),
              _AddRecipeButton(
                onTap: () {
                  HapticFeedback.lightImpact();
                  context.push('/recipes?action=add');
                },
              ),
            ],
          ),
          const SizedBox(height: 24),

          Row(
            children: [
              Expanded(
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.04),
                    borderRadius: BorderRadius.circular(100),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.1),
                    ),
                  ),
                  child: TextField(
                    controller: _searchController,
                    onChanged: (v) => _loadRecipes(),
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 14,
                    ),
                    decoration: const InputDecoration(
                      hintText: 'Search...',
                      filled: false,
                      border: InputBorder.none,
                      enabledBorder: InputBorder.none,
                      focusedBorder: InputBorder.none,
                      contentPadding: EdgeInsets.symmetric(vertical: 12),
                      prefixIcon: Icon(
                        Icons.search_rounded,
                        size: 20,
                        color: AppTheme.textSecondary,
                      ),
                      prefixIconConstraints: BoxConstraints(
                        minWidth: 40,
                        minHeight: 40,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              _SidebarSortMenu(
                current: _currentSort,
                onChanged: (v) {
                  setState(() => _currentSort = v);
                  _loadRecipes();
                },
              ),
            ],
          ),
          const SizedBox(height: 24),

          Expanded(
            child: BlocBuilder<RecipeBloc, RecipeState>(
              builder: (context, state) {
                if (state is RecipeLoading) {
                  return Center(
                    child: LoadingAnimationWidget.staggeredDotsWave(
                      color: AppTheme.accent,
                      size: 30,
                    ),
                  );
                } else if (state is RecipeLoaded) {
                  final recipes = state.recipes;
                  if (recipes.isEmpty) {
                    return const Center(
                      child: Text(
                        'No recipes found 🕵️‍♂️',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                    );
                  }
                  return ListView.builder(
                    physics: const BouncingScrollPhysics(),
                    padding: const EdgeInsets.only(
                      bottom: 24,
                    ), // Reduced padding now that outer bounds stop above Nav menu
                    itemCount: recipes.length,
                    itemBuilder: (context, index) {
                      final recipe = recipes[index];
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 12.0),
                        child:
                            _SidebarRecipeCard(
                                  recipe: recipe,
                                  onDragStarted: widget.onDragStarted,
                                  onDragEnd: widget.onDragEnd,
                                )
                                .animate()
                                .fadeIn(
                                  delay: Duration(milliseconds: index * 50),
                                )
                                .slideX(begin: -0.1),
                      );
                    },
                  );
                }
                return const SizedBox.shrink();
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _SidebarRecipeCard extends StatefulWidget {
  final Recipe recipe;
  final VoidCallback? onDragEnd;
  final VoidCallback? onDragStarted;
  const _SidebarRecipeCard({
    required this.recipe,
    this.onDragEnd,
    this.onDragStarted,
  });

  @override
  State<_SidebarRecipeCard> createState() => _SidebarRecipeCardState();
}

class _SidebarRecipeCardState extends State<_SidebarRecipeCard> {
  bool _hovered = false;

  String _getRecipeEmoji(Recipe r) {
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
      cursor: SystemMouseCursors.grab,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: Draggable<Recipe>(
        data: widget.recipe,
        onDragStarted: () {
          HapticFeedback.selectionClick();
          widget.onDragStarted?.call();
        },
        onDragEnd: (_) => widget.onDragEnd?.call(),
        feedback: Material(
          color: Colors.transparent,
          child: Transform.rotate(
            angle: 0.05,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                child: Container(
                  width: 240,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.9),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: AppTheme.accent, width: 2),
                    boxShadow: [
                      BoxShadow(
                        color: AppTheme.accent.withValues(alpha: 0.3),
                        blurRadius: 20,
                        offset: const Offset(0, 10),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      Text(
                        _getRecipeEmoji(widget.recipe),
                        style: const TextStyle(fontSize: 32),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          widget.recipe.name,
                          style: const TextStyle(
                            color: AppTheme.textPrimary,
                            fontWeight: FontWeight.w900,
                            fontSize: 16,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
        childWhenDragging: Opacity(
          opacity: 0.2,
          child: AnimatedContainer(
            duration: 200.ms,
            curve: Curves.easeOutQuart,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.6),
              border: Border.all(color: Colors.white),
              borderRadius: BorderRadius.circular(20),
            ),
            child: _buildCardContent(),
          ),
        ),
        child: AnimatedContainer(
          duration: 200.ms,
          curve: Curves.easeOutQuart,
          transform: Matrix4.diagonal3Values(
            _hovered ? 1.02 : 1.0,
            _hovered ? 1.02 : 1.0,
            1.0,
          ),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: _hovered
                ? Colors.white.withValues(alpha: 0.9)
                : Colors.white.withValues(alpha: 0.6),
            border: Border.all(
              color: _hovered
                  ? AppTheme.accent.withValues(alpha: 0.3)
                  : Colors.white,
            ),
            borderRadius: BorderRadius.circular(20),
            boxShadow: _hovered
                ? [
                    BoxShadow(
                      color: AppTheme.accent.withValues(alpha: 0.05),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ]
                : [],
          ),
          child: _buildCardContent(),
        ),
      ),
    );
  }

  Widget _buildCardContent() {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(10),
          decoration: const BoxDecoration(
            color: AppTheme.surfaceVariant,
            shape: BoxShape.circle,
          ),
          child: Text(
            _getRecipeEmoji(widget.recipe),
            style: const TextStyle(fontSize: 20),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                widget.recipe.name,
                style: const TextStyle(
                  color: AppTheme.textPrimary,
                  fontWeight: FontWeight.w900,
                  fontSize: 14,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 4),
              Row(
                children: [
                  const Icon(
                    Icons.timer_rounded,
                    size: 12,
                    color: AppTheme.textSecondary,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    '${widget.recipe.prepTimeMinutes}m',
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: AppTheme.textSecondary,
                    ),
                  ),
                  const SizedBox(width: 12),
                  const Icon(
                    Icons.local_fire_department_rounded,
                    size: 12,
                    color: AppTheme.accentAlt,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    '${widget.recipe.calories}',
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: AppTheme.textSecondary,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _SidebarSortMenu extends StatelessWidget {
  final String? current;
  final ValueChanged<String?> onChanged;

  static const _options = {
    '-created_at': '✨ Newest',
    'prep_time_minutes': '⚡ Speed',
    '-calories': '🔥 Bulk',
    '-protein_g': '🍗 Gains',
  };

  const _SidebarSortMenu({required this.current, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<String?>(
      onSelected: onChanged,
      color: Colors.white.withValues(alpha: 0.95),
      offset: const Offset(0, 45),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      itemBuilder: (_) => _options.entries.map((e) {
        final isSelected = current == e.key;
        return PopupMenuItem(
          value: e.key,
          child: Text(
            e.value,
            style: TextStyle(
              fontSize: 13,
              fontWeight: isSelected ? FontWeight.w900 : FontWeight.w600,
              color: isSelected ? AppTheme.accent : AppTheme.textPrimary,
            ),
          ),
        );
      }).toList(),
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: AppTheme.surfaceVariant,
          shape: BoxShape.circle,
          border: Border.all(color: Colors.white),
        ),
        child: const Icon(Icons.sort_rounded, size: 18, color: AppTheme.accent),
      ),
    );
  }
}

class _AddRecipeButton extends StatefulWidget {
  final VoidCallback onTap;
  const _AddRecipeButton({required this.onTap});

  @override
  State<_AddRecipeButton> createState() => _AddRecipeButtonState();
}

class _AddRecipeButtonState extends State<_AddRecipeButton> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: 200.ms,
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: _hovered
                ? AppTheme.accent
                : AppTheme.accent.withValues(alpha: 0.1),
            shape: BoxShape.circle,
            border: Border.all(
              color: _hovered
                  ? Colors.white
                  : AppTheme.accent.withValues(alpha: 0.2),
            ),
          ),
          child: Icon(
            Icons.add_rounded,
            size: 20,
            color: _hovered ? Colors.white : AppTheme.accent,
          ),
        ),
      ),
    );
  }
}
