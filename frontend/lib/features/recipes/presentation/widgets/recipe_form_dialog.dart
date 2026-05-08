import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:loading_animation_widget/loading_animation_widget.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/theme/glass_container.dart';
import '../../../../core/widgets/neon_button.dart';
import '../bloc/recipe_bloc.dart';
import '../bloc/recipe_event.dart';
import '../../data/models/recipe.dart';
import '../../data/repositories/recipe_repository.dart';

class RecipeFormDialog extends StatefulWidget {
  final Recipe? existingRecipe;

  const RecipeFormDialog({super.key, this.existingRecipe});

  /// Returns the form widget for embedding inside [VibeModal].
  static Widget content({Recipe? existingRecipe}) {
    return RecipeFormDialog(existingRecipe: existingRecipe);
  }

  @override
  State<RecipeFormDialog> createState() => _RecipeFormDialogState();
}

class _RecipeFormDialogState extends State<RecipeFormDialog> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameController;
  late TextEditingController _instructionsController;
  late TextEditingController _prepTimeController;
  late TextEditingController _caloriesController;
  late TextEditingController _proteinController;
  late TextEditingController _carbsController;
  late TextEditingController _fatController;
  late List<String> _selectedTagNames;
  late List<RecipeIngredient> _ingredients;
  final _newTagController = TextEditingController();
  List<RecipeTag> _allTags = [];
  bool _loadingTags = true;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.existingRecipe?.name);
    _instructionsController = TextEditingController(
      text: widget.existingRecipe?.instructions,
    );
    _prepTimeController = TextEditingController(
      text: widget.existingRecipe?.prepTimeMinutes.toString(),
    );
    _caloriesController = TextEditingController(
      text: widget.existingRecipe?.calories.toString(),
    );
    _proteinController = TextEditingController(
      text: widget.existingRecipe?.proteinG.toString(),
    );
    _carbsController = TextEditingController(
      text: widget.existingRecipe?.carbsG.toString(),
    );
    _fatController = TextEditingController(
      text: widget.existingRecipe?.fatG.toString(),
    );
    _selectedTagNames =
        widget.existingRecipe?.tags.map((t) => t.name).toList() ?? [];
    _ingredients = List.from(widget.existingRecipe?.ingredients ?? []);
    _loadTags();
  }

  Future<void> _loadTags() async {
    try {
      final tags = await RecipeRepository().getTags();
      if (mounted) {
        setState(() {
          _allTags = tags;
          _loadingTags = false;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _loadingTags = false;
        });
      }
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _instructionsController.dispose();
    _prepTimeController.dispose();
    _caloriesController.dispose();
    _proteinController.dispose();
    _carbsController.dispose();
    _fatController.dispose();
    _newTagController.dispose();
    super.dispose();
  }

  void _submit() {
    if (_formKey.currentState!.validate()) {
      final payload = {
        'name': _nameController.text,
        'instructions': _instructionsController.text,
        'prep_time_minutes': int.parse(_prepTimeController.text),
        'calories': int.parse(_caloriesController.text),
        'protein_g': double.parse(_proteinController.text),
        'carbs_g': double.parse(_carbsController.text),
        'fat_g': double.parse(_fatController.text),
        'tags': _selectedTagNames,
        'ingredients': _ingredients
            .map(
              (e) => {
                'name': e.name,
                'quantity': e.quantity,
                'unit': e.unit,
                'category': e.category,
              },
            )
            .toList(),
        'is_public': true,
      };

      if (widget.existingRecipe == null) {
        context.read<RecipeBloc>().add(CreateRecipeRequested(payload));
      } else {
        context.read<RecipeBloc>().add(
          UpdateRecipeRequested(widget.existingRecipe!.id, payload),
        );
      }
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _formKey,
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(
                  widget.existingRecipe == null
                      ? '🍳 New Recipe'
                      : '📝 Edit Recipe',
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
                const Spacer(),
                IconButton(
                  icon: const Icon(Icons.close_rounded),
                  onPressed: () => Navigator.pop(context),
                ),
              ],
            ),
            const Divider(height: 32),
            _buildLabel('Recipe Name'),
            TextFormField(
              controller: _nameController,
              decoration: const InputDecoration(hintText: 'e.g. Avocado Toast 🥑'),
              validator: (v) => v?.isEmpty ?? true ? 'Name required' : null,
            ).animate().fadeIn(delay: 50.ms),
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildLabel('Prep Time (min)'),
                      TextFormField(
                        controller: _prepTimeController,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          prefixIcon: Icon(Icons.timer_outlined, size: 18),
                        ),
                        validator: (v) => int.tryParse(v ?? '') == null ? 'Invalid' : null,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildLabel('Calories'),
                      TextFormField(
                        controller: _caloriesController,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          prefixIcon: Icon(Icons.local_fire_department_outlined, size: 18),
                        ),
                        validator: (v) => int.tryParse(v ?? '') == null ? 'Invalid' : null,
                      ),
                    ],
                  ),
                ),
              ],
            ).animate().fadeIn(delay: 100.ms),
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildLabel('Protein (g)'),
                      TextFormField(
                        controller: _proteinController,
                        keyboardType: const TextInputType.numberWithOptions(decimal: true),
                        decoration: const InputDecoration(
                          prefixIcon: Icon(Icons.fitness_center_rounded, size: 16),
                        ),
                        validator: (v) => double.tryParse(v ?? '') == null ? 'Invalid' : null,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildLabel('Carbs (g)'),
                      TextFormField(
                        controller: _carbsController,
                        keyboardType: const TextInputType.numberWithOptions(decimal: true),
                        decoration: const InputDecoration(
                          prefixIcon: Icon(Icons.bakery_dining_rounded, size: 16),
                        ),
                        validator: (v) => double.tryParse(v ?? '') == null ? 'Invalid' : null,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildLabel('Fat (g)'),
                      TextFormField(
                        controller: _fatController,
                        keyboardType: const TextInputType.numberWithOptions(decimal: true),
                        decoration: const InputDecoration(
                          prefixIcon: Icon(Icons.opacity_rounded, size: 16),
                        ),
                        validator: (v) => double.tryParse(v ?? '') == null ? 'Invalid' : null,
                      ),
                    ],
                  ),
                ),
              ],
            ).animate().fadeIn(delay: 120.ms),
            const SizedBox(height: 20),
            _buildLabel('Category Tags'),
            _loadingTags
                ? Center(
                    child: LoadingAnimationWidget.halfTriangleDot(
                      color: AppTheme.accent, size: 24,
                    ),
                  )
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Wrap(
                        spacing: 8, runSpacing: 8,
                        children: _allTags.map((tag) {
                          final isSelected = _selectedTagNames.contains(tag.name);
                          return FilterChip(
                            label: Text(tag.name),
                            selected: isSelected,
                            onSelected: (selected) {
                              setState(() {
                                if (selected) {
                                  _selectedTagNames.add(tag.name);
                                } else {
                                  _selectedTagNames.remove(tag.name);
                                }
                              });
                            },
                            selectedColor: AppTheme.accent.withValues(alpha: 0.2),
                            checkmarkColor: AppTheme.accent,
                            labelStyle: TextStyle(
                              color: isSelected ? AppTheme.accent : AppTheme.textSecondary,
                              fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                              fontSize: 12,
                            ),
                          );
                        }).toList(),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: TextField(
                              controller: _newTagController,
                              decoration: const InputDecoration(
                                hintText: 'Add new tag...',
                                isDense: true,
                                contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          IconButton(
                            icon: const Icon(Icons.add_circle_outline_rounded, color: AppTheme.accent),
                            onPressed: () {
                              final name = _newTagController.text.trim();
                              if (name.isNotEmpty && !_selectedTagNames.contains(name)) {
                                setState(() {
                                  _selectedTagNames.add(name);
                                  if (!_allTags.any((t) => t.name == name)) {
                                    _allTags.add(RecipeTag(id: 0, name: name));
                                  }
                                  _newTagController.clear();
                                });
                              }
                            },
                          ),
                        ],
                      ),
                    ],
                  ).animate().fadeIn(delay: 150.ms),
            const SizedBox(height: 20),
            Row(
              children: [
                _buildLabel('Ingredients'),
                const Spacer(),
                IconButton(
                  icon: const Icon(Icons.add_circle_outline_rounded, color: AppTheme.accent, size: 20),
                  onPressed: _showIngredientPicker,
                  tooltip: 'Add ingredients from grocery list',
                ),
              ],
            ),
            if (_ingredients.isEmpty)
              Text(
                'No ingredients added yet. Click + to add some!',
                style: TextStyle(color: AppTheme.textSecondary.withValues(alpha: 0.6), fontSize: 12),
              )
            else
              Wrap(
                spacing: 8, runSpacing: 8,
                children: _ingredients.map((ing) {
                  return Chip(
                    label: Text('${ing.quantity} ${ing.unit} ${ing.name}'),
                    onDeleted: () => setState(() => _ingredients.remove(ing)),
                    backgroundColor: AppTheme.accent.withValues(alpha: 0.1),
                    side: BorderSide(color: AppTheme.accent.withValues(alpha: 0.2)),
                    labelStyle: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold),
                    deleteIconColor: AppTheme.accent,
                  );
                }).toList(),
              ),
            const SizedBox(height: 20),
            _buildLabel('Instructions'),
            TextFormField(
              controller: _instructionsController,
              maxLines: 5,
              decoration: const InputDecoration(
                hintText: 'Step 1: Toast the bread...\nStep 2: Smash the avocado...',
                alignLabelWithHint: true,
              ),
              validator: (v) => v?.isEmpty ?? true ? 'Instructions required' : null,
            ).animate().fadeIn(delay: 200.ms),
            const SizedBox(height: 32),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Discard'),
                ),
                const SizedBox(width: 16),
                NeonButton(
                  label: widget.existingRecipe == null ? 'Save Recipe ✨' : 'Update Recipe 💾',
                  onPressed: _submit,
                ),
              ],
            ).animate().fadeIn(delay: 250.ms),
          ],
        ),
      ),
    );
  }

  Future<void> _showIngredientPicker() async {
    final suggestions = await RecipeRepository().getIngredientSuggestions();
    if (!mounted) return;

    showDialog(
      context: context,
      builder: (ctx) => IngredientPickerDialog(
        suggestions: suggestions,
        onSelected: (List<RecipeIngredient> selected) {
          setState(() {
            _ingredients.addAll(selected);
          });
        },
      ),
    );
  }

  Widget _buildLabel(String label) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0, left: 4),
      child: Text(
        label,
        style: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w800,
          color: AppTheme.textSecondary,
          letterSpacing: 0.5,
        ),
      ),
    );
  }
}

class IngredientPickerDialog extends StatefulWidget {
  final List<Map<String, dynamic>> suggestions;
  final Function(List<RecipeIngredient>) onSelected;

  const IngredientPickerDialog({
    super.key,
    required this.suggestions,
    required this.onSelected,
  });

  @override
  State<IngredientPickerDialog> createState() => _IngredientPickerDialogState();
}

class _IngredientPickerDialogState extends State<IngredientPickerDialog> {
  final List<Map<String, dynamic>> _selectedItems = [];
  String _searchQuery = '';

  // Custom item controllers
  final _nameController = TextEditingController();
  final _qtyController = TextEditingController();
  final _unitController = TextEditingController();
  final _catController = TextEditingController();

  @override
  void dispose() {
    _nameController.dispose();
    _qtyController.dispose();
    _unitController.dispose();
    _catController.dispose();
    super.dispose();
  }

  void _addManual() {
    if (_nameController.text.isNotEmpty && _qtyController.text.isNotEmpty) {
      final ing = RecipeIngredient(
        id: 0,
        name: _nameController.text,
        quantity: double.tryParse(_qtyController.text) ?? 0,
        unit: _unitController.text.isEmpty ? 'pcs' : _unitController.text,
        category: _catController.text.isEmpty ? 'Other' : _catController.text,
      );
      widget.onSelected([ing]);
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final filtered = widget.suggestions
        .where(
          (s) => s['name'].toString().toLowerCase().contains(
            _searchQuery.toLowerCase(),
          ),
        )
        .toList();

    return BackdropFilter(
      filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
      child: Dialog(
        backgroundColor: Colors.transparent,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 800),
          child:
              GlassContainer(
                    padding: const EdgeInsets.all(32),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Text(
                              '🥗 Add Ingredients',
                              style: Theme.of(context).textTheme.headlineMedium,
                            ),
                            const Spacer(),
                            IconButton(
                              icon: const Icon(Icons.close_rounded),
                              onPressed: () => Navigator.pop(context),
                            ),
                          ],
                        ),
                        const Divider(height: 40),

                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // LEFT COLUMN: Suggestions
                            Expanded(
                              flex: 3,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  _buildSubHeader('Quick Add from History'),
                                  const SizedBox(height: 16),
                                  TextField(
                                    decoration: InputDecoration(
                                      hintText: 'Search items...',
                                      prefixIcon: const Icon(
                                        Icons.search,
                                        size: 20,
                                      ),
                                      filled: true,
                                      fillColor: Colors.white.withValues(
                                        alpha: 0.05,
                                      ),
                                      border: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(12),
                                        borderSide: BorderSide.none,
                                      ),
                                    ),
                                    onChanged: (v) =>
                                        setState(() => _searchQuery = v),
                                  ),
                                  const SizedBox(height: 16),
                                  Container(
                                    height: 300,
                                    decoration: BoxDecoration(
                                      color: Colors.black.withValues(
                                        alpha: 0.1,
                                      ),
                                      borderRadius: BorderRadius.circular(16),
                                      border: Border.all(
                                        color: Colors.white.withValues(
                                          alpha: 0.1,
                                        ),
                                      ),
                                    ),
                                    child: filtered.isEmpty
                                        ? Center(
                                            child: Text(
                                              'No items found',
                                              style: TextStyle(
                                                color: AppTheme.textSecondary,
                                              ),
                                            ),
                                          )
                                        : ListView.separated(
                                            padding: const EdgeInsets.symmetric(
                                              vertical: 8,
                                            ),
                                            itemCount: filtered.length,
                                            separatorBuilder: (ctx, idx) =>
                                                Divider(
                                                  height: 1,
                                                  color: Colors.white
                                                      .withValues(alpha: 0.05),
                                                ),
                                            itemBuilder: (ctx, idx) {
                                              final item = filtered[idx];
                                              final isSelected = _selectedItems
                                                  .contains(item);
                                              return CheckboxListTile(
                                                title: Text(
                                                  item['name'],
                                                  style: const TextStyle(
                                                    fontWeight: FontWeight.w600,
                                                  ),
                                                ),
                                                subtitle: Text(
                                                  item['category'],
                                                  style: TextStyle(
                                                    color: AppTheme.accent,
                                                    fontSize: 11,
                                                  ),
                                                ),
                                                value: isSelected,
                                                activeColor: AppTheme.accent,
                                                checkboxShape:
                                                    RoundedRectangleBorder(
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                            4,
                                                          ),
                                                    ),
                                                onChanged: (val) {
                                                  setState(() {
                                                    if (val!) {
                                                      _selectedItems.add(item);
                                                    } else {
                                                      _selectedItems.remove(
                                                        item,
                                                      );
                                                    }
                                                  });
                                                },
                                              );
                                            },
                                          ),
                                  ),
                                ],
                              ),
                            ),

                            const SizedBox(width: 32),
                            Container(
                              width: 1,
                              height: 350,
                              color: Colors.white.withValues(alpha: 0.1),
                            ),
                            const SizedBox(width: 32),

                            // RIGHT COLUMN: Manual Add
                            Expanded(
                              flex: 2,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  _buildSubHeader('Add Custom Item'),
                                  const SizedBox(height: 24),
                                  _customField(
                                    _nameController,
                                    'Ingredient Name',
                                    Icons.restaurant_menu_rounded,
                                  ),
                                  const SizedBox(height: 16),
                                  Row(
                                    children: [
                                      Expanded(
                                        child: _customField(
                                          _qtyController,
                                          'Quantity',
                                          Icons.scale_rounded,
                                          isNum: true,
                                        ),
                                      ),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: _customField(
                                          _unitController,
                                          'Unit (g, ml, pcs)',
                                          Icons.straighten_rounded,
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 16),
                                  _customField(
                                    _catController,
                                    'Category (Vegetables, Dairy...)',
                                    Icons.category_rounded,
                                  ),
                                  const SizedBox(height: 32),
                                  SizedBox(
                                    width: double.infinity,
                                    child: NeonButton(
                                      label: 'Add Custom Item ✨',
                                      onPressed: _addManual,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 40),

                        Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            Text(
                              _selectedItems.isEmpty
                                  ? 'No items selected'
                                  : '${_selectedItems.length} items selected',
                              style: TextStyle(
                                color: AppTheme.textSecondary,
                                fontStyle: FontStyle.italic,
                              ),
                            ),
                            const SizedBox(width: 24),
                            TextButton(
                              onPressed: () => Navigator.pop(context),
                              child: const Text('Cancel'),
                            ),
                            const SizedBox(width: 16),
                            NeonButton(
                              label: 'Add Selected from History 📦',
                              onPressed: _selectedItems.isEmpty
                                  ? null
                                  : () {
                                      final selectedIngs = _selectedItems
                                          .map(
                                            (s) => RecipeIngredient(
                                              id: 0,
                                              name: s['name'],
                                              quantity: 1.0,
                                              unit: s['unit'] ?? 'pcs',
                                              category:
                                                  s['category'] ?? 'Other',
                                            ),
                                          )
                                          .toList();
                                      widget.onSelected(selectedIngs);
                                      Navigator.pop(context);
                                    },
                            ),
                          ],
                        ),
                      ],
                    ),
                  )
                  .animate()
                  .scale(
                    begin: const Offset(0.8, 0.8),
                    duration: 500.ms,
                    curve: Curves.elasticOut,
                  )
                  .fadeIn(duration: 400.ms),
        ),
      ),
    );
  }

  Widget _buildSubHeader(String title) {
    return Text(
      title.toUpperCase(),
      style: const TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.bold,
        letterSpacing: 1.2,
        color: AppTheme.accent,
      ),
    );
  }

  Widget _customField(
    TextEditingController ctrl,
    String label,
    IconData icon, {
    bool isNum = false,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 11,
            color: AppTheme.textSecondary,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: ctrl,
          keyboardType: isNum
              ? const TextInputType.numberWithOptions(decimal: true)
              : TextInputType.text,
          decoration: InputDecoration(
            prefixIcon: Icon(icon, size: 18),
            hintText: 'Enter $label...',
            isDense: true,
          ),
        ),
      ],
    );
  }
}
