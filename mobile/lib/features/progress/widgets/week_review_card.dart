import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';

class WeekReviewCard extends StatelessWidget {
  final int workouts;
  final int goal;
  final int streak;
  final int hydration;

  const WeekReviewCard({
    super.key,
    required this.workouts,
    required this.goal,
    required this.streak,
    required this.hydration,
  });

  @override
  Widget build(BuildContext context) {
    final tokens = context.appColors;

    return Container(
      decoration: BoxDecoration(
        color: tokens.cardSurface,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: tokens.border),
      ),
      child: Column(
        children: [
          _ReviewTile(
            title: 'Workouts completed',
            trailing: '$workouts/$goal',
          ),
          Divider(height: 1, color: tokens.border),
          _ReviewTile(
            title: 'Meal logging streak',
            trailing: '$streak days',
          ),
          Divider(height: 1, color: tokens.border),
          _ReviewTile(
            title: 'Hydration target',
            trailing: '$hydration%',
          ),
        ],
      ),
    );
  }
}

class _ReviewTile extends StatelessWidget {
  final String title;
  final String trailing;
  const _ReviewTile({required this.title, required this.trailing});

  @override
  Widget build(BuildContext context) {
    final tokens = context.appColors;
    final scheme = Theme.of(context).colorScheme;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(title,
              style: TextStyle(
                  color: tokens.textPrimary, fontWeight: FontWeight.w600)),
          Text(trailing,
              style: TextStyle(
                  color: scheme.primary, fontWeight: FontWeight.w800)),
        ],
      ),
    );
  }
}
