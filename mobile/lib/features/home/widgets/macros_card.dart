import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';

const _kProteinGoal = 120.0; // grams — matches frontend PROTEIN_GOAL
const _kCarbsGoal = 200.0;   // grams — matches frontend CARBS_GOAL

class MacrosCard extends StatelessWidget {
  final double proteinG;
  final double carbsG;

  const MacrosCard({
    super.key,
    required this.proteinG,
    required this.carbsG,
  });

  String get _focusLabel {
    if (proteinG == 0 && carbsG == 0) return 'No meals logged yet';
    final proteinPct = proteinG / _kProteinGoal;
    final carbsPct = carbsG / _kCarbsGoal;
    return proteinPct >= carbsPct ? 'Protein focus day' : 'Carbs focus day';
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.appColors;
    final scheme = Theme.of(context).colorScheme;

    return Container(
      padding: const EdgeInsets.all(20),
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
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildHeader(tokens, scheme),
          const SizedBox(height: 24),
          Text(
            _focusLabel,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: tokens.textPrimary,
            ),
          ),
          const SizedBox(height: 24),
          _MacroProgress(
            emoji: '🥩',
            title: 'Protein',
            current: proteinG,
            goal: _kProteinGoal,
            color: scheme.primary,
          ),
          const SizedBox(height: 18),
          _MacroProgress(
            emoji: '🍞',
            title: 'Carbs',
            current: carbsG,
            goal: _kCarbsGoal,
            color: Colors.orange,
          ),
        ],
      ),
    );
  }

  Widget _buildHeader(AppColorTokens tokens, ColorScheme scheme) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Nutrition',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800),
            ),
            SizedBox(height: 4),
            Text(
              "Today's macro balance",
              style: TextStyle(color: Colors.grey, fontSize: 12),
            ),
          ],
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          decoration: BoxDecoration(
            color: tokens.chipBackground,
            borderRadius: BorderRadius.circular(18),
          ),
          child: Icon(Icons.restaurant, color: scheme.primary, size: 20),
        ),
      ],
    );
  }
}

class _MacroProgress extends StatelessWidget {
  final String emoji;
  final String title;
  final double current;
  final double goal;
  final Color color;

  const _MacroProgress({
    required this.emoji,
    required this.title,
    required this.current,
    required this.goal,
    required this.color,
  });

  double get _progress => goal > 0 ? (current / goal).clamp(0.0, 1.0) : 0.0;
  String get _label => '${current.round()}g / ${goal.round()}g';
  String get _percentage => '${(_progress * 100).round()}%';

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          children: [
            Text(emoji, style: const TextStyle(fontSize: 20)),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                title,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            Text(
              _percentage,
              style: TextStyle(color: color, fontWeight: FontWeight.w700),
            ),
          ],
        ),
        const SizedBox(height: 10),
        ClipRRect(
          borderRadius: BorderRadius.circular(20),
          child: LinearProgressIndicator(
            value: _progress,
            minHeight: 10,
            color: color,
            backgroundColor: color.withValues(alpha: 0.12),
          ),
        ),
        const SizedBox(height: 8),
        Align(
          alignment: Alignment.centerRight,
          child: Text(
            _label,
            style: const TextStyle(color: Colors.grey, fontSize: 12),
          ),
        ),
      ],
    );
  }
}
