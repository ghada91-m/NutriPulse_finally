import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';
import '../models/ingredient_model.dart';
import '../services/home_service.dart';

// ---------------------------------------------------------------------------
// Internal model — not persisted, lives only while the sheet is open
// ---------------------------------------------------------------------------

class _AddedIngredient {
  final int ingredientId;
  final String name;
  final double quantityGrams;
  final double proteinG;
  final double carbsG;

  const _AddedIngredient({
    required this.ingredientId,
    required this.name,
    required this.quantityGrams,
    required this.proteinG,
    required this.carbsG,
  });
}

// ---------------------------------------------------------------------------
// Public entry point
// ---------------------------------------------------------------------------

void showAddMealSheet(BuildContext context, {required VoidCallback onMealAdded}) {
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => AddMealSheet(onMealAdded: onMealAdded),
  );
}

// ---------------------------------------------------------------------------
// Sheet widget
// ---------------------------------------------------------------------------

class AddMealSheet extends StatefulWidget {
  final VoidCallback onMealAdded;

  const AddMealSheet({super.key, required this.onMealAdded});

  @override
  State<AddMealSheet> createState() => _AddMealSheetState();
}

class _AddMealSheetState extends State<AddMealSheet> {
  final _mealNameController = TextEditingController();
  final _searchController = TextEditingController();
  final _quantityController = TextEditingController();
  final _quantityFocusNode = FocusNode();

  List<Ingredient> _allIngredients = [];
  Ingredient? _pickedIngredient;
  final List<_AddedIngredient> _added = [];

  bool _loadingIngredients = false;
  bool _submitting = false;
  String? _error;

  // ---------------------------------------------------------------------------
  // Derived state (recomputed on every build)
  // ---------------------------------------------------------------------------

  List<Ingredient> get _suggestions {
    // Hide suggestions once an ingredient has been picked
    if (_pickedIngredient != null) return const [];
    final query = _searchController.text.toLowerCase();
    if (query.isEmpty) return const [];
    return _allIngredients
        .where((i) => i.name.toLowerCase().contains(query))
        .take(6)
        .toList();
  }

  bool get _canAdd {
    if (_pickedIngredient == null) return false;
    final qty = double.tryParse(_quantityController.text);
    return qty != null && qty > 0;
  }

  bool get _canSubmit =>
      _mealNameController.text.trim().isNotEmpty &&
      _added.isNotEmpty &&
      !_submitting;

  double get _totalProtein => _added.fold(0, (s, i) => s + i.proteinG);
  double get _totalCarbs => _added.fold(0, (s, i) => s + i.carbsG);
  int get _totalCalories => ((_totalProtein + _totalCarbs) * 4).round();

  // ---------------------------------------------------------------------------
  // Lifecycle
  // ---------------------------------------------------------------------------

  @override
  void initState() {
    super.initState();
    _fetchIngredients();
    // Rebuild when any input changes so derived getters stay in sync
    _mealNameController.addListener(() => setState(() {}));
    _searchController.addListener(() => setState(() {}));
    _quantityController.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _mealNameController.dispose();
    _searchController.dispose();
    _quantityController.dispose();
    _quantityFocusNode.dispose();
    super.dispose();
  }

  // ---------------------------------------------------------------------------
  // Logic
  // ---------------------------------------------------------------------------

  Future<void> _fetchIngredients() async {
    setState(() => _loadingIngredients = true);
    try {
      final ingredients = await HomeService.instance.fetchIngredients();
      if (mounted) setState(() => _allIngredients = ingredients);
    } catch (_) {
      // Silently fail; search field will show empty results
    } finally {
      if (mounted) setState(() => _loadingIngredients = false);
    }
  }

  void _selectIngredient(Ingredient ingredient) {
    // Set _pickedIngredient first so the listener-triggered rebuild sees it
    setState(() => _pickedIngredient = ingredient);
    _searchController.text = ingredient.name; // triggers listener → rebuild
    _quantityFocusNode.requestFocus();
  }

  void _addIngredient() {
    final qty = double.tryParse(_quantityController.text);
    if (_pickedIngredient == null || qty == null || qty <= 0) return;

    final ingredient = _pickedIngredient!;
    setState(() {
      _added.add(_AddedIngredient(
        ingredientId: ingredient.id,
        name: ingredient.name,
        quantityGrams: qty,
        proteinG: (ingredient.proteinPer100g / 100) * qty,
        carbsG: (ingredient.carbsPer100g / 100) * qty,
      ));
      _pickedIngredient = null;
    });
    _searchController.clear();   // triggers rebuild via listener
    _quantityController.clear(); // triggers rebuild via listener
  }

  void _removeIngredient(int index) => setState(() => _added.removeAt(index));

  Future<void> _submit() async {
    if (!_canSubmit) return;
    setState(() {
      _submitting = true;
      _error = null;
    });
    try {
      await HomeService.instance.addMeal(
        name: _mealNameController.text.trim(),
        ingredients: _added
            .map((i) => {
                  'ingredientId': i.ingredientId,
                  'quantityGrams': i.quantityGrams,
                })
            .toList(),
      );
      if (!mounted) return;
      widget.onMealAdded();
      Navigator.of(context).pop();
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _error = 'Failed to save meal. Please try again.';
        _submitting = false;
      });
    }
  }

  void _close() {
    if (_submitting) return;
    Navigator.of(context).pop();
  }

  // ---------------------------------------------------------------------------
  // Build
  // ---------------------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    final tokens = context.appColors;

    return Padding(
      // Lift the sheet above the keyboard
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: Container(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(context).height * 0.92,
        ),
        decoration: BoxDecoration(
          color: tokens.cardSurface,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(30)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const _Handle(),
            _SheetHeader(onClose: _close),
            const Divider(height: 1),
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _MealNameField(controller: _mealNameController),
                    const SizedBox(height: 24),
                    _buildIngredientSection(),
                    if (_added.isNotEmpty) ...[
                      const SizedBox(height: 20),
                      _AddedIngredientsList(
                        items: _added,
                        onRemove: _removeIngredient,
                      ),
                      const SizedBox(height: 16),
                      _NutritionSummary(
                        totalProtein: _totalProtein,
                        totalCarbs: _totalCarbs,
                        totalCalories: _totalCalories,
                      ),
                    ],
                    if (_error != null) ...[
                      const SizedBox(height: 12),
                      _ErrorBanner(message: _error!),
                    ],
                    const SizedBox(height: 20),
                  ],
                ),
              ),
            ),
            const Divider(height: 1),
            _SheetFooter(
              onCancel: _close,
              onSave: _canSubmit ? _submit : null,
              submitting: _submitting,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildIngredientSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Add Ingredients',
          style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 12),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: _IngredientSearchField(
                controller: _searchController,
                loading: _loadingIngredients,
              ),
            ),
            const SizedBox(width: 8),
            _QuantityField(
              controller: _quantityController,
              focusNode: _quantityFocusNode,
              onSubmitted: _addIngredient,
            ),
            const SizedBox(width: 8),
            _AddIngredientButton(
              enabled: _canAdd,
              onTap: _addIngredient,
            ),
          ],
        ),
        if (_suggestions.isNotEmpty) ...[
          const SizedBox(height: 4),
          _SuggestionsList(
            suggestions: _suggestions,
            onSelect: _selectIngredient,
          ),
        ],
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Private sub-widgets (each has one responsibility)
// ---------------------------------------------------------------------------

class _Handle extends StatelessWidget {
  const _Handle();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        margin: const EdgeInsets.only(top: 12, bottom: 8),
        width: 40,
        height: 4,
        decoration: BoxDecoration(
          color: Colors.grey.shade300,
          borderRadius: BorderRadius.circular(2),
        ),
      ),
    );
  }
}

class _SheetHeader extends StatelessWidget {
  final VoidCallback onClose;

  const _SheetHeader({required this.onClose});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 4, 8, 12),
      child: Row(
        children: [
          const Expanded(
            child: Text(
              'Log a Meal',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.close),
            onPressed: onClose,
          ),
        ],
      ),
    );
  }
}

class _MealNameField extends StatelessWidget {
  final TextEditingController controller;

  const _MealNameField({required this.controller});

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      textCapitalization: TextCapitalization.words,
      decoration: InputDecoration(
        labelText: 'Meal Name',
        hintText: 'e.g. Grilled Chicken Salad',
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
        filled: true,
      ),
    );
  }
}

class _IngredientSearchField extends StatelessWidget {
  final TextEditingController controller;
  final bool loading;

  const _IngredientSearchField({
    required this.controller,
    required this.loading,
  });

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      decoration: InputDecoration(
        hintText: 'Search ingredient',
        prefixIcon: const Icon(Icons.search, size: 20),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        filled: true,
        suffixIcon: loading
            ? const Padding(
                padding: EdgeInsets.all(10),
                child: SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
              )
            : null,
      ),
    );
  }
}

class _QuantityField extends StatelessWidget {
  final TextEditingController controller;
  final FocusNode focusNode;
  final VoidCallback onSubmitted;

  const _QuantityField({
    required this.controller,
    required this.focusNode,
    required this.onSubmitted,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 72,
      child: TextField(
        controller: controller,
        focusNode: focusNode,
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        decoration: InputDecoration(
          hintText: 'g',
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
          filled: true,
        ),
        onSubmitted: (_) => onSubmitted(),
      ),
    );
  }
}

class _AddIngredientButton extends StatelessWidget {
  final bool enabled;
  final VoidCallback onTap;

  const _AddIngredientButton({required this.enabled, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return SizedBox(
      height: 48,
      width: 48,
      child: ElevatedButton(
        onPressed: enabled ? onTap : null,
        style: ElevatedButton.styleFrom(
          backgroundColor: scheme.primary,
          foregroundColor: Colors.white,
          disabledBackgroundColor: Colors.grey.shade200,
          padding: EdgeInsets.zero,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
        child: const Icon(Icons.add),
      ),
    );
  }
}

class _SuggestionsList extends StatelessWidget {
  final List<Ingredient> suggestions;
  final void Function(Ingredient) onSelect;

  const _SuggestionsList({
    required this.suggestions,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    final tokens = context.appColors;

    return Container(
      constraints: const BoxConstraints(maxHeight: 220),
      decoration: BoxDecoration(
        color: tokens.cardSurface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: tokens.border),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ListView.separated(
        shrinkWrap: true,
        padding: const EdgeInsets.symmetric(vertical: 4),
        itemCount: suggestions.length,
        separatorBuilder: (context, index) =>
            const Divider(height: 1, indent: 16, endIndent: 16),
        itemBuilder: (_, index) {
          final ingredient = suggestions[index];
          return ListTile(
            dense: true,
            title: Text(
              ingredient.name,
              style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
            ),
            subtitle: Text(
              '${ingredient.proteinPer100g}g protein · ${ingredient.carbsPer100g}g carbs per 100g',
              style: const TextStyle(fontSize: 11),
            ),
            onTap: () => onSelect(ingredient),
          );
        },
      ),
    );
  }
}

class _AddedIngredientsList extends StatelessWidget {
  final List<_AddedIngredient> items;
  final void Function(int index) onRemove;

  const _AddedIngredientsList({
    required this.items,
    required this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Ingredients (${items.length})',
          style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 8),
        for (int i = 0; i < items.length; i++)
          _IngredientRow(
            item: items[i],
            onRemove: () => onRemove(i),
          ),
      ],
    );
  }
}

class _IngredientRow extends StatelessWidget {
  final _AddedIngredient item;
  final VoidCallback onRemove;

  const _IngredientRow({required this.item, required this.onRemove});

  @override
  Widget build(BuildContext context) {
    final tokens = context.appColors;

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.fromLTRB(14, 10, 6, 10),
      decoration: BoxDecoration(
        color: tokens.chipBackground,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.name,
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                  ),
                ),
                Text(
                  '${item.quantityGrams.round()}g · '
                  '${item.proteinG.toStringAsFixed(1)}g protein · '
                  '${item.carbsG.toStringAsFixed(1)}g carbs',
                  style: const TextStyle(fontSize: 11, color: Colors.grey),
                ),
              ],
            ),
          ),
          IconButton(
            icon: const Icon(Icons.delete_outline, color: Colors.red, size: 20),
            onPressed: onRemove,
            visualDensity: VisualDensity.compact,
          ),
        ],
      ),
    );
  }
}

class _NutritionSummary extends StatelessWidget {
  final double totalProtein;
  final double totalCarbs;
  final int totalCalories;

  const _NutritionSummary({
    required this.totalProtein,
    required this.totalCarbs,
    required this.totalCalories,
  });

  @override
  Widget build(BuildContext context) {
    final tokens = context.appColors;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: tokens.cardSurface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: tokens.border),
      ),
      child: Column(
        children: [
          _NutritionRow(
            label: 'Protein',
            value: '${totalProtein.toStringAsFixed(1)} g',
          ),
          const SizedBox(height: 6),
          _NutritionRow(
            label: 'Carbs',
            value: '${totalCarbs.toStringAsFixed(1)} g',
          ),
          const Divider(height: 18),
          _NutritionRow(
            label: 'Estimated calories',
            value: '$totalCalories kcal',
            bold: true,
          ),
        ],
      ),
    );
  }
}

class _NutritionRow extends StatelessWidget {
  final String label;
  final String value;
  final bool bold;

  const _NutritionRow({
    required this.label,
    required this.value,
    this.bold = false,
  });

  @override
  Widget build(BuildContext context) {
    final tokens = context.appColors;
    final weight = bold ? FontWeight.w700 : FontWeight.w400;

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 14,
            fontWeight: weight,
            color: bold ? tokens.textPrimary : tokens.textSecondary,
          ),
        ),
        Text(
          value,
          style: TextStyle(
            fontSize: 14,
            fontWeight: weight,
            color: tokens.textPrimary,
          ),
        ),
      ],
    );
  }
}

class _ErrorBanner extends StatelessWidget {
  final String message;

  const _ErrorBanner({required this.message});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.red.shade50,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.red.shade200),
      ),
      child: Row(
        children: [
          const Icon(Icons.error_outline, color: Colors.red, size: 18),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              message,
              style: const TextStyle(color: Colors.red, fontSize: 13),
            ),
          ),
        ],
      ),
    );
  }
}

class _SheetFooter extends StatelessWidget {
  final VoidCallback onCancel;
  final VoidCallback? onSave;
  final bool submitting;

  const _SheetFooter({
    required this.onCancel,
    required this.onSave,
    required this.submitting,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
      child: Row(
        children: [
          Expanded(
            child: OutlinedButton(
              onPressed: submitting ? null : onCancel,
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14)),
              ),
              child: const Text('Cancel'),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            flex: 2,
            child: ElevatedButton(
              onPressed: onSave,
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14)),
              ),
              child: submitting
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        valueColor:
                            AlwaysStoppedAnimation<Color>(Colors.white),
                      ),
                    )
                  : const Text(
                      'Save Meal',
                      style: TextStyle(fontWeight: FontWeight.w700),
                    ),
            ),
          ),
        ],
      ),
    );
  }
}
