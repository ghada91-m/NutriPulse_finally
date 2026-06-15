import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';

class BmiCard extends StatelessWidget {
  final double bmi;
  final String status;
  final int healthScore;

  const BmiCard({
    super.key,
    required this.bmi,
    required this.status,
    required this.healthScore,
  });

  Color _statusColor(ColorScheme scheme) {
    if (status == 'Healthy') return scheme.primary;
    if (status == 'Overweight') return Colors.orange;
    if (status == 'Obese') return Colors.red;
    return Colors.blue;
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.appColors;
    final scheme = Theme.of(context).colorScheme;
    final color = _statusColor(scheme);

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: tokens.cardSurface,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Current Health Status',
                  style: TextStyle(
                    color: tokens.textSecondary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  status,
                  style: TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.w900,
                    color: color,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'BMI ${bmi.toStringAsFixed(1)} • Healthy range 18.5 - 24.9',
                  style: TextStyle(color: tokens.textSecondary, fontSize: 12),
                ),
              ],
            ),
          ),
          SizedBox(
            width: 86,
            height: 86,
            child: Stack(
              alignment: Alignment.center,
              children: [
                CircularProgressIndicator(
                  value: healthScore / 100,
                  strokeWidth: 9,
                  color: color,
                  backgroundColor: color.withValues(alpha: 0.12),
                ),
                Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      '$healthScore',
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w900,
                        color: tokens.textPrimary,
                      ),
                    ),
                    Text(
                      'Score',
                      style: TextStyle(
                        fontSize: 11,
                        color: tokens.textSecondary,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
