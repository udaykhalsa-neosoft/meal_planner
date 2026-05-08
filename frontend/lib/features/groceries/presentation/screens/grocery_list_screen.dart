import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:loading_animation_widget/loading_animation_widget.dart';
import 'dart:ui';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/theme/glass_container.dart';
import '../../../../core/widgets/animated_gradient_bg.dart';
import '../../../../core/widgets/neon_button.dart';
import '../../../../core/widgets/vibe_modal.dart';
import '../bloc/grocery_bloc.dart';
import '../bloc/grocery_event.dart';
import '../bloc/grocery_state.dart';
import '../../data/repositories/grocery_repository.dart';
import '../../../../core/utils/vibe_snackbar.dart';
import '../../../../core/widgets/floating_nav_bar.dart';
import '../../../../core/widgets/grub_top_bar.dart';
import '../../../../core/utils/responsive.dart';

class GroceryListScreen extends StatefulWidget {
  final String weekStartDate;
  final String planId;

  const GroceryListScreen({
    super.key,
    this.weekStartDate = '',
    this.planId = '',
  });

  @override
  State<GroceryListScreen> createState() => _GroceryListScreenState();
}

class _GroceryListScreenState extends State<GroceryListScreen> {
  @override
  void initState() {
    super.initState();
    final week = widget.weekStartDate.isEmpty
        ? _getWeekStartDate()
        : widget.weekStartDate;
    context.read<GroceryBloc>().add(FetchGroceryListRequested(week));
  }

  String _getWeekStartDate() {
    final d = DateTime.now();
    final weekday = d.weekday; // Mon=1, Sun=7
    final monday = d.subtract(Duration(days: weekday - 1));
    return '${monday.year}-${monday.month.toString().padLeft(2, '0')}-${monday.day.toString().padLeft(2, '0')}';
  }

  Map<String, List<GroceryItemData>> _groupByCategory(
    List<GroceryItemData> items,
  ) {
    final map = <String, List<GroceryItemData>>{};
    for (final item in items) {
      map.putIfAbsent(item.category, () => []).add(item);
    }
    final sorted = Map.fromEntries(
      map.entries.toList()..sort((a, b) {
        final aAllDone = a.value.every((i) => i.isPurchased);
        final bAllDone = b.value.every((i) => i.isPurchased);
        if (aAllDone != bAllDone) return aAllDone ? 1 : -1;
        return a.key.compareTo(b.key);
      }),
    );
    return sorted;
  }

  String _categoryEmoji(String category) {
    final cat = category.toLowerCase();
    if (cat.contains('produce') ||
        cat.contains('fruit') ||
        cat.contains('veg')) {
      return '🥦';
    }
    if (cat.contains('dairy')) return '🥛';
    if (cat.contains('meat')) return '🥩';
    if (cat.contains('pantry') || cat.contains('grain')) return '🍝';
    if (cat.contains('frozen')) return '🧊';
    if (cat.contains('bakery') || cat.contains('bread')) return '🍞';
    if (cat.contains('beverage') || cat.contains('drink')) return '🥤';
    if (cat.contains('snack')) return '🍿';
    return '🛒';
  }

  void _showAddItemDialog(BuildContext context, int groceryListId) {
    final nameController = TextEditingController();
    final quantityController = TextEditingController(text: '1');
    final unitController = TextEditingController(text: 'piece');
    final categoryController = TextEditingController(text: 'Other');

    VibeModal.show(
      context: context,
      maxWidth: 400,
      padding: const EdgeInsets.all(28),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text(
            '✨ Drop an Item',
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.w900),
          ),
          const SizedBox(height: 24),
          _VibeTextField(
            controller: nameController,
            label: 'Item Name',
            hint: 'e.g. Oat Milk',
            autofocus: true,
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                flex: 2,
                child: _VibeTextField(
                  controller: quantityController,
                  label: 'Qty',
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                flex: 3,
                child: _VibeTextField(
                  controller: unitController,
                  label: 'Unit',
                  hint: 'piece/g/ml',
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          _VibeTextField(
            controller: categoryController,
            label: 'Category',
            hint: 'Dairy, Produce...',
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
                    fontWeight: FontWeight.bold,
                    color: AppTheme.textSecondary,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              NeonButton(
                label: 'Add to Cart',
                onPressed: () {
                  final name = nameController.text.trim();
                  final qty = double.tryParse(quantityController.text) ?? 1.0;
                  if (name.isEmpty) return;
                  HapticFeedback.mediumImpact();
                  context.read<GroceryBloc>().add(
                    AddCustomItemRequested(
                      groceryListId: groceryListId,
                      name: name,
                      quantity: qty,
                      unit: unitController.text.trim().isEmpty
                          ? 'piece'
                          : unitController.text.trim(),
                      category: categoryController.text.trim().isEmpty
                          ? 'Other'
                          : categoryController.text.trim(),
                    ),
                  );
                  Navigator.pop(context);
                },
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _showEditQuantityDialog(BuildContext context, GroceryItemData item) {
    final controller = TextEditingController(
      text: item.quantity.toStringAsFixed(1),
    );

    VibeModal.show(
      context: context,
      maxWidth: 350,
      padding: const EdgeInsets.all(28),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text(
            '🔢 Adjust Bag',
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.w900),
          ),
          const SizedBox(height: 8),
          Text(
            item.name,
            style: const TextStyle(
              color: AppTheme.accent,
              fontWeight: FontWeight.bold,
              fontSize: 16,
            ),
          ),
          const SizedBox(height: 24),
          TextField(
            controller: controller,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            autofocus: true,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 32,
              fontWeight: FontWeight.w900,
              color: AppTheme.textPrimary,
            ),
            decoration: InputDecoration(
              suffixText: item.unit,
              suffixStyle: const TextStyle(
                fontSize: 16,
                color: AppTheme.textSecondary,
                fontWeight: FontWeight.bold,
              ),
              contentPadding: const EdgeInsets.all(20),
              filled: true,
              fillColor: AppTheme.surfaceVariant.withValues(alpha: 0.5),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(20),
                borderSide: BorderSide.none,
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
                    fontWeight: FontWeight.bold,
                    color: AppTheme.textSecondary,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              NeonButton(
                label: 'Save',
                onPressed: () {
                  final qty = double.tryParse(controller.text);
                  if (qty != null && qty > 0) {
                    HapticFeedback.mediumImpact();
                    context.read<GroceryBloc>().add(
                      UpdateItemQuantity(item.id, qty),
                    );
                  }
                  Navigator.pop(context);
                },
              ),
            ],
          ),
        ],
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
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 800),
                child: Column(
                  children: [
                    GrubTopBar(
                      titleText: isMobile ? null : 'Grocery List',
                      actions: [
                        _RegenerateButton(
                          onTap: () {
                            HapticFeedback.mediumImpact();
                            context.read<GroceryBloc>().add(
                              GenerateGroceryListRequested(
                                widget.weekStartDate.isEmpty
                                    ? _getWeekStartDate()
                                    : widget.weekStartDate,
                                planId: widget.planId.isNotEmpty
                                    ? widget.planId
                                    : null,
                              ),
                            );
                          },
                        ),
                      ],
                    ),

                    Expanded(
                      child: BlocConsumer<GroceryBloc, GroceryState>(
                        listener: (context, state) {
                          if (state is GroceryError) {
                            HapticFeedback.vibrate();
                            VibeSnackbar.show(
                              context,
                              message: '💀 ${state.message}',
                              type: SnackBarType.error,
                            );
                          }
                        },
                        builder: (context, state) {
                          if (state is GroceryLoading) {
                            return Center(
                              child: LoadingAnimationWidget.staggeredDotsWave(
                                color: AppTheme.accent,
                                size: 50,
                              ),
                            );
                          }

                          if (state is GroceryEmpty) {
                            return _buildEmptyState(
                              context,
                              state.weekStartDate,
                            );
                          }

                          if (state is GroceryLoaded ||
                              state is GroceryItemUpdating) {
                            final groceryList =
                                (state as GroceryLoaded).groceryList;
                            final grouped = _groupByCategory(groceryList.items);
                            final purchasedCount = groceryList.items
                                .where((i) => i.isPurchased)
                                .length;
                            final total = groceryList.items.length;

                            return Column(
                              children: [
                                _buildProgressHeader(purchasedCount, total),

                                Expanded(
                                  child: ListView.builder(
                                    physics: const BouncingScrollPhysics(),
                                    padding: EdgeInsets.fromLTRB(
                                      isMobile ? 16 : 24,
                                      8,
                                      isMobile ? 16 : 24,
                                      isMobile
                                          ? 160
                                          : 120, // Increased bottom padding to prevent overlap
                                    ),
                                    itemCount: grouped.length,
                                    itemBuilder: (context, index) {
                                      final category = grouped.keys.elementAt(
                                        index,
                                      );
                                      final items = grouped[category]!;
                                      final allDone = items.every(
                                        (i) => i.isPurchased,
                                      );

                                      return _CategoryBento(
                                            category: category,
                                            emoji: _categoryEmoji(category),
                                            items: items,
                                            allDone: allDone,
                                            onToggle: (id, checked) {
                                              context.read<GroceryBloc>().add(
                                                ToggleItemPurchased(
                                                  id,
                                                  checked,
                                                ),
                                              );
                                            },
                                            onEditQuantity: (item) =>
                                                _showEditQuantityDialog(
                                                  context,
                                                  item,
                                                ),
                                            onDelete: (id) {
                                              HapticFeedback.heavyImpact();
                                              context.read<GroceryBloc>().add(
                                                DeleteItemRequested(id),
                                              );
                                            },
                                          )
                                          .animate()
                                          .fadeIn(
                                            delay: Duration(
                                              milliseconds: index * 50,
                                            ),
                                          )
                                          .slideY(
                                            begin: 0.05,
                                            curve: Curves.easeOutCubic,
                                          );
                                    },
                                  ),
                                ),
                              ],
                            );
                          }
                          return const SizedBox.shrink();
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const FloatingNavBar(activeRoute: '/list'),
        ],
      ),
      floatingActionButton: BlocBuilder<GroceryBloc, GroceryState>(
        builder: (context, state) {
          if (state is GroceryLoaded) {
            return Padding(
              padding: EdgeInsets.only(
                bottom: isMobile ? 80.0 : 0.0,
              ), // Lift FAB over navbar
              child: NeonButton(
                onPressed: () =>
                    _showAddItemDialog(context, state.groceryList.id),
                label: 'Add Item ✨',
                icon: Icons.add_shopping_cart_rounded,
              ).animate().scale(curve: Curves.easeOutQuart).fadeIn(),
            );
          }
          return const SizedBox.shrink();
        },
      ),
    );
  }

  Widget _buildProgressHeader(int purchasedCount, int total) {
    final double percent = total > 0 ? purchasedCount / total : 0;
    final bool isDone = percent == 1.0 && total > 0;

    return LayoutBuilder(
      builder: (context, constraints) {
        final isMobile = constraints.maxWidth < 600;
        return Padding(
          padding: EdgeInsets.symmetric(
            horizontal: isMobile ? 16 : 24,
            vertical: 16,
          ),
          child: GlassContainer(
            padding: EdgeInsets.all(isMobile ? 16 : 20),
            borderRadius: 32,
            glowColor: isDone ? AppTheme.success : AppTheme.highlight,
            child: Row(
              children: [
                Stack(
                  alignment: Alignment.center,
                  children: [
                    SizedBox(
                      width: isMobile ? 52 : 60,
                      height: isMobile ? 52 : 60,
                      child: CircularProgressIndicator(
                        value: percent,
                        strokeWidth: 8,
                        strokeCap: StrokeCap.round,
                        backgroundColor: AppTheme.surfaceVariant.withValues(
                          alpha: 0.5,
                        ),
                        color: isDone
                            ? AppTheme.success
                            : AppTheme.highlightAlt,
                      ),
                    ),
                    Text(
                      '${(percent * 100).toInt()}%',
                      style: TextStyle(
                        fontSize: isMobile ? 12 : 14,
                        fontWeight: FontWeight.w900,
                        color: isDone ? AppTheme.success : AppTheme.textPrimary,
                      ),
                    ),
                  ],
                ),
                SizedBox(width: isMobile ? 12 : 20),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        isDone ? 'Quest Complete! 🎉' : 'Fridge Level Up',
                        style: TextStyle(
                          fontWeight: FontWeight.w900,
                          fontSize: isMobile ? 16 : 18,
                          letterSpacing: -0.5,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        isDone
                            ? 'You got everything!'
                            : '$purchasedCount of $total items in the bag',
                        style: const TextStyle(
                          color: AppTheme.textSecondary,
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
                if (isDone)
                  const Icon(
                    Icons.verified_rounded,
                    color: AppTheme.success,
                    size: 36,
                  ).animate().scale(curve: Curves.easeOutQuart),
              ],
            ),
          ),
        ).animate().fadeIn().slideX(begin: -0.05);
      },
    );
  }

  Widget _buildEmptyState(BuildContext context, String week) {
    return Center(
      child:
          Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text('🛒', style: TextStyle(fontSize: 100))
                      .animate(onPlay: (c) => c.repeat(reverse: true))
                      .moveY(
                        begin: 0,
                        end: -15,
                        duration: 1.5.seconds,
                        curve: Curves.easeInOutSine,
                      )
                      .rotate(begin: -0.05, end: 0.05, duration: 2.seconds),
                  const SizedBox(height: 32),
                  const Text(
                    'The Bag is Empty',
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.w900,
                      letterSpacing: -1,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Generate a list from your meal plan ✨',
                    style: TextStyle(
                      color: AppTheme.textSecondary,
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(height: 40),
                  NeonButton(
                    label: 'Generate List Now 🚀',
                    gradient: AppTheme.liquidGradient,
                    onPressed: () {
                      HapticFeedback.heavyImpact();
                      context.read<GroceryBloc>().add(
                        GenerateGroceryListRequested(
                          week,
                          planId: widget.planId.isNotEmpty
                              ? widget.planId
                              : null,
                        ),
                      );
                    },
                  ),
                ],
              )
              .animate()
              .fadeIn(duration: 500.ms)
              .scale(begin: const Offset(0.9, 0.9), curve: Curves.easeOutCubic),
    );
  }
}

class _CategoryBento extends StatelessWidget {
  final String category;
  final String emoji;
  final List<GroceryItemData> items;
  final bool allDone;
  final Function(int, bool) onToggle;
  final Function(GroceryItemData) onEditQuantity;
  final Function(int) onDelete;

  const _CategoryBento({
    required this.category,
    required this.emoji,
    required this.items,
    required this.allDone,
    required this.onToggle,
    required this.onEditQuantity,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: 300.ms,
      margin: const EdgeInsets.only(bottom: 24),
      decoration: BoxDecoration(
        color: allDone
            ? AppTheme.success.withValues(alpha: 0.05)
            : Colors.white.withValues(alpha: 0.6),
        borderRadius: BorderRadius.circular(32),
        border: Border.all(
          color: allDone
              ? AppTheme.success.withValues(alpha: 0.3)
              : Colors.white,
          width: 2,
        ),
        boxShadow: allDone ? [] : AppTheme.bentoShadow,
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(30),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: (allDone ? AppTheme.success : AppTheme.accent)
                            .withValues(alpha: 0.15),
                        shape: BoxShape.circle,
                      ),
                      child: Text(emoji, style: const TextStyle(fontSize: 20)),
                    ),
                    const SizedBox(width: 12),
                    Text(
                      category.toUpperCase(),
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w900,
                        color: allDone
                            ? AppTheme.success
                            : AppTheme.textPrimary,
                        letterSpacing: 1.0,
                      ),
                    ),
                    const Spacer(),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: AppTheme.surfaceVariant,
                        borderRadius: BorderRadius.circular(100),
                      ),
                      child: Text(
                        '${items.where((i) => i.isPurchased).length}/${items.length}',
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                          color: AppTheme.textSecondary,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const Divider(height: 1, color: Colors.black12),
              ...items.map(
                (item) => _GroceryItemTile(
                  item: item,
                  onToggle: (val) => onToggle(item.id, val),
                  onEdit: () => onEditQuantity(item),
                  onDelete: () => onDelete(item.id),
                ),
              ),
              const SizedBox(height: 8),
            ],
          ),
        ),
      ),
    );
  }
}

class _GroceryItemTile extends StatelessWidget {
  final GroceryItemData item;
  final ValueChanged<bool> onToggle;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const _GroceryItemTile({
    required this.item,
    required this.onToggle,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () {
        HapticFeedback.lightImpact();
        onToggle(!item.isPurchased);
      },
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          children: [
            _VibeCheckbox(
              value: item.isPurchased,
              onChanged: (val) {
                HapticFeedback.lightImpact();
                onToggle(val);
              },
            ),
            const SizedBox(width: 16),
            Expanded(
              child: AnimatedDefaultTextStyle(
                duration: 250.ms,
                curve: Curves.easeOutQuart,
                style: TextStyle(
                  fontSize: 16,
                  color: item.isPurchased
                      ? AppTheme.textMuted
                      : AppTheme.textPrimary,
                  fontWeight: item.isPurchased
                      ? FontWeight.w600
                      : FontWeight.w800,
                  decoration: item.isPurchased
                      ? TextDecoration.lineThrough
                      : TextDecoration.none,
                  decorationColor: AppTheme.textMuted,
                  decorationThickness: 2,
                ),
                child: Text(item.name),
              ),
            ),
            GestureDetector(
              onTap: onEdit,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: item.isPurchased
                      ? Colors.transparent
                      : AppTheme.accent.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(100),
                  border: Border.all(
                    color: item.isPurchased
                        ? AppTheme.glassBorder
                        : Colors.transparent,
                  ),
                ),
                child: Text(
                  '${item.quantity % 1 == 0 ? item.quantity.toInt() : item.quantity.toStringAsFixed(1)} ${item.unit}',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w900,
                    color: item.isPurchased
                        ? AppTheme.textMuted
                        : AppTheme.accent,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 8),
            _GlassIconButton(
              icon: Icons.delete_outline_rounded,
              isDestructive: true,
              onTap: onDelete,
            ),
          ],
        ),
      ),
    );
  }
}

class _VibeCheckbox extends StatefulWidget {
  final bool value;
  final ValueChanged<bool> onChanged;

  const _VibeCheckbox({required this.value, required this.onChanged});

  @override
  State<_VibeCheckbox> createState() => _VibeCheckboxState();
}

class _VibeCheckboxState extends State<_VibeCheckbox> {
  bool _isPressed = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => setState(() => _isPressed = true),
      onTapUp: (_) {
        setState(() => _isPressed = false);
        widget.onChanged(!widget.value);
      },
      onTapCancel: () => setState(() => _isPressed = false),
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: 1.0, end: _isPressed ? 0.8 : 1.0),
        duration: const Duration(milliseconds: 150),
        curve: Curves.easeOutQuart,
        builder: (context, scale, child) =>
            Transform.scale(scale: scale, child: child),
        child: AnimatedContainer(
          duration: 250.ms,
          curve: Curves.easeOutCubic,
          width: 28,
          height: 28,
          decoration: BoxDecoration(
            color: widget.value ? AppTheme.success : Colors.white,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: widget.value
                  ? AppTheme.success
                  : AppTheme.textMuted.withValues(alpha: 0.5),
              width: 2,
            ),
            boxShadow: widget.value
                ? [
                    BoxShadow(
                      color: AppTheme.success.withValues(alpha: 0.4),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ]
                : [],
          ),
          child: widget.value
              ? const Icon(
                  Icons.check_rounded,
                  size: 20,
                  color: Colors.white,
                ).animate().scale(curve: Curves.easeOutQuart)
              : null,
        ),
      ),
    );
  }
}

class _GlassIconButton extends StatefulWidget {
  final IconData icon;
  final VoidCallback onTap;
  final bool isDestructive;

  const _GlassIconButton({
    required this.icon,
    required this.onTap,
    this.isDestructive = false,
  });

  @override
  State<_GlassIconButton> createState() => _GlassIconButtonState();
}

class _GlassIconButtonState extends State<_GlassIconButton> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final color = widget.isDestructive ? AppTheme.error : AppTheme.textPrimary;

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: 150.ms,
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: _hovered
                ? color.withValues(alpha: 0.1)
                : Colors.white.withValues(alpha: 0.5),
            shape: BoxShape.circle,
            border: Border.all(
              color: _hovered
                  ? color.withValues(alpha: 0.3)
                  : Colors.transparent,
            ),
          ),
          child: Icon(
            widget.icon,
            size: 18,
            color: _hovered ? color : AppTheme.textSecondary,
          ),
        ),
      ),
    );
  }
}

class _VibeTextField extends StatelessWidget {
  final TextEditingController controller;
  final String label;
  final String? hint;
  final bool autofocus;
  final TextInputType? keyboardType;

  const _VibeTextField({
    required this.controller,
    required this.label,
    this.hint,
    this.autofocus = false,
    this.keyboardType,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 4, bottom: 8),
          child: Text(
            label,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w800,
              color: AppTheme.textSecondary,
            ),
          ),
        ),
        TextField(
          controller: controller,
          autofocus: autofocus,
          keyboardType: keyboardType,
          style: const TextStyle(fontWeight: FontWeight.w700),
          decoration: InputDecoration(
            hintText: hint,
            filled: true,
            fillColor: Colors.white.withValues(alpha: 0.6),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 16,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: BorderSide.none,
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: const BorderSide(color: AppTheme.accent, width: 2),
            ),
          ),
        ),
      ],
    );
  }
}

class _RegenerateButton extends StatelessWidget {
  final VoidCallback onTap;
  const _RegenerateButton({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          color: AppTheme.accent.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(100),
          border: Border.all(color: AppTheme.accent.withValues(alpha: 0.2)),
        ),
        child: const Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.refresh_rounded, size: 18, color: AppTheme.accent),
            SizedBox(width: 8),
            Text(
              'Regenerate',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w800,
                color: AppTheme.accent,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
