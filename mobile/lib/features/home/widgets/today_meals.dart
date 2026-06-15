import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';
import '../models/home_data_model.dart';

const _kCardColors = [
  Color(0xffFFE6D8),
  Color(0xffDDF4E5),
  Color(0xffE8F0FE),
  Color(0xffFFF3CD),
  Color(0xffF3E5F5),
  Color(0xffE0F7FA),
];

class TodayMeals extends StatelessWidget {
  final List<HomeMeal> meals;
  final ValueChanged<int> onEdit;
  final ValueChanged<HomeMeal> onDelete;

  const TodayMeals({
    super.key,
    required this.meals,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildHeader(scheme),
        const SizedBox(height: 18),
        if (meals.isEmpty)
          const _EmptyState()
        else
          _buildMealList(),
      ],
    );
  }

  Widget _buildHeader(ColorScheme scheme) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        const Text(
          "Today's Meals",
          style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800),
        ),
        Text(
          'See all',
          style: TextStyle(color: scheme.primary, fontWeight: FontWeight.w600),
        ),
      ],
    );
  }

  Widget _buildMealList() {
    return Column(
      children: [
        for (int i = 0; i < meals.length; i++) ...[
          _MealCard(
            meal: meals[i],
            color: _kCardColors[i % _kCardColors.length],
            onEdit: onEdit,
            onDelete: onDelete,
          ),
          if (i < meals.length - 1) const SizedBox(height: 16),
        ],
      ],
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    final tokens = context.appColors;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
        color: tokens.cardSurface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: tokens.border),
      ),
      child: const Column(
        children: [
          Icon(Icons.restaurant, size: 48, color: Colors.grey),
          SizedBox(height: 12),
          Text(
            'No meals logged today yet.',
            style: TextStyle(color: Colors.grey),
          ),
        ],
      ),
    );
  }
}

class _MealCard extends StatelessWidget {
  final HomeMeal meal;
  final Color color;
  final ValueChanged<int> onEdit;
  final ValueChanged<HomeMeal> onDelete;

  const _MealCard({
    required this.meal,
    required this.color,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final tokens = context.appColors;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: tokens.cardSurface,
        borderRadius: BorderRadius.circular(30),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 18,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Row(
        children: [
          _MealIcon(color: color),
          const SizedBox(width: 16),
          Expanded(
            child: _MealInfo(
              meal: meal,
              onEdit: onEdit,
              onDelete: onDelete,
            ),
          ),
        ],
      ),
    );
  }
}

class _MealIcon extends StatelessWidget {
  final Color color;

  const _MealIcon({required this.color});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Container(
      width: 92,
      height: 92,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Icon(Icons.restaurant, size: 40, color: scheme.primary),
    );
  }
}

class _MealInfo extends StatelessWidget {
  final HomeMeal meal;
  final ValueChanged<int> onEdit;
  final ValueChanged<HomeMeal> onDelete;

  const _MealInfo({
    required this.meal,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final tokens = context.appColors;
    final scheme = Theme.of(context).colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            _MealTypeBadge(tokens: tokens, scheme: scheme),
            const Spacer(),
            IconButton(
              icon: const Icon(Icons.edit_outlined, size: 18),
              onPressed: () => onEdit(meal.id),
              style: IconButton.styleFrom(
                foregroundColor: scheme.primary,
                visualDensity: VisualDensity.compact,
              ),
            ),
            IconButton(
              icon: const Icon(Icons.delete_outline, size: 18),
              onPressed: () => onDelete(meal),
              style: IconButton.styleFrom(
                foregroundColor: Colors.red,
                visualDensity: VisualDensity.compact,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Text(
          meal.name,
          style: TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.w700,
            color: tokens.textPrimary,
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        const SizedBox(height: 10),
        Text(
          '${meal.calories} kcal',
          style: TextStyle(
            color: scheme.primary,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            _Chip(label: '${meal.proteinG.round()}g Protein', color: scheme.primary),
            _Chip(label: '${meal.carbsG.round()}g Carbs',    color: Colors.orange),
          ],
        ),
      ],
    );
  }
}

class _MealTypeBadge extends StatelessWidget {
  final AppColorTokens tokens;
  final ColorScheme scheme;

  const _MealTypeBadge({required this.tokens, required this.scheme});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: tokens.chipBackground,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        'MEAL',
        style: TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.w700,
          color: scheme.primary,
        ),
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  final String label;
  final Color color;

  const _Chip({required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: TextStyle(color: color, fontSize: 11, fontWeight: FontWeight.w700),
      ),
    );
  }
}
