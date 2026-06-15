import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';

class FoodItemTile extends StatelessWidget {
  final String title;
  final String calories;

  const FoodItemTile({
    super.key,
    required this.title,
    required this.calories,
  });

  @override
  Widget build(BuildContext context) {
    final tokens = context.appColors;

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: tokens.cardSurface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: tokens.border),
      ),
      child: Row(
        children: [
          Container(
            width: 50,
            height: 50,
            decoration: BoxDecoration(
              color: tokens.chipBackground,
              borderRadius: BorderRadius.circular(12),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: tokens.textPrimary,
                  ),
                ),
                Text(
                  calories,
                  style: TextStyle(color: tokens.textSecondary),
                ),
              ],
            ),
          ),
          Icon(Icons.edit, color: tokens.textSecondary),
        ],
      ),
    );
  }
}
