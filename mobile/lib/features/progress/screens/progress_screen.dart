import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/provider/progress_provider.dart';
import '../../../core/theme/app_theme.dart';
import '../models/health_score_model.dart';
import '../models/health_status_model.dart';
import '../models/goal_progress_model.dart';
import '../models/nutrition_progress_model.dart';
import '../models/hydration_progress_model.dart';
import '../models/activity_progress_model.dart';
import '../models/sleep_progress_model.dart';
import '../models/weekly_summary_model.dart';

class ProgressScreen extends StatefulWidget {
  const ProgressScreen({super.key});

  @override
  State<ProgressScreen> createState() => _ProgressScreenState();
}

class _ProgressScreenState extends State<ProgressScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ProgressProvider>().loadAll();
    });
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.appColors;
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      body: SafeArea(
        child: Consumer<ProgressProvider>(
          builder: (context, p, _) {
            return RefreshIndicator(
              onRefresh: () => context.read<ProgressProvider>().refresh(),
              color: scheme.primary,
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildHeader(tokens),
                    const SizedBox(height: 20),
                    if (p.errors.isNotEmpty) ...[
                      _ErrorBanner(errors: p.errors),
                      const SizedBox(height: 16),
                    ],
                    _SectionLabel(label: 'Overview'),
                    const SizedBox(height: 12),
                    p.staticLoading
                        ? _CardSkeleton(height: 220)
                        : _HealthScoreCard(data: p.scoreData),
                    const SizedBox(height: 16),
                    p.staticLoading
                        ? _CardSkeleton(height: 130)
                        : _HealthStatusCard(data: p.statusData),
                    const SizedBox(height: 16),
                    p.staticLoading
                        ? _CardSkeleton(height: 150)
                        : _GoalProgressCard(data: p.goalData),
                    const SizedBox(height: 24),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        _SectionLabel(label: 'Analytics'),
                        _PeriodSelector(
                          selected: p.days,
                          onSelect: (d) =>
                              context.read<ProgressProvider>().setDays(d),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    p.periodLoading
                        ? _CardSkeleton(height: 140)
                        : _NutritionCard(data: p.nutritionData),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: p.periodLoading
                              ? _CardSkeleton(height: 140)
                              : _HydrationCard(data: p.hydrationData),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: p.periodLoading
                              ? _CardSkeleton(height: 140)
                              : _ActivityCard(data: p.activityData),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    p.periodLoading
                        ? _CardSkeleton(height: 160)
                        : _SleepCard(data: p.sleepData),
                    const SizedBox(height: 24),
                    _SectionLabel(label: 'This Week'),
                    const SizedBox(height: 12),
                    p.staticLoading
                        ? _CardSkeleton(height: 160)
                        : _WeeklySummaryCard(data: p.weeklyData),
                    const SizedBox(height: 32),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildHeader(AppColorTokens tokens) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Health Progress',
          style: TextStyle(
            fontSize: 28,
            fontWeight: FontWeight.w900,
            color: tokens.textPrimary,
            letterSpacing: -0.5,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          'Track your journey to a healthier you.',
          style: TextStyle(fontSize: 14, color: tokens.textSecondary),
        ),
      ],
    );
  }
}

// ── Error banner ──────────────────────────────────────────────────────────────

class _ErrorBanner extends StatelessWidget {
  final List<String> errors;
  const _ErrorBanner({required this.errors});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.red.shade50,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.red.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            Icon(Icons.warning_amber_rounded, color: Colors.red.shade600, size: 18),
            const SizedBox(width: 8),
            Text(
              'Some sections failed to load',
              style: TextStyle(
                fontWeight: FontWeight.w700,
                color: Colors.red.shade700,
                fontSize: 13,
              ),
            ),
          ]),
          const SizedBox(height: 6),
          ...errors.map((e) => Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text(e,
                    style: TextStyle(fontSize: 12, color: Colors.red.shade600)),
              )),
        ],
      ),
    );
  }
}

// ── Health Score Card ─────────────────────────────────────────────────────────

class _HealthScoreCard extends StatelessWidget {
  final HealthScoreModel? data;
  const _HealthScoreCard({this.data});

  @override
  Widget build(BuildContext context) {
    if (data == null) {
      return const _EmptyCard(label: 'Health Score', icon: Icons.favorite_rounded);
    }

    final scheme = Theme.of(context).colorScheme;
    final score = data!.score;
    final components = [
      ('BMI', data!.bmiScore),
      ('Calories', data!.calorieScore),
      ('Hydration', data!.hydrationScore),
      ('Activity', data!.activityScore),
      ('Sleep', data!.sleepScore),
    ];

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [scheme.primary, scheme.primary.withValues(alpha: 0.75)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(22),
      ),
      child: Column(
        children: [
          Row(
            children: [
              SizedBox(
                width: 90,
                height: 90,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    CircularProgressIndicator(
                      value: 1.0,
                      strokeWidth: 8,
                      valueColor: AlwaysStoppedAnimation(
                          Colors.white.withValues(alpha: 0.25)),
                    ),
                    CircularProgressIndicator(
                      value: score / 100.0,
                      strokeWidth: 8,
                      valueColor: const AlwaysStoppedAnimation(Colors.white),
                    ),
                    Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          '$score',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 24,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                        const Text(
                          'pts',
                          style: TextStyle(color: Colors.white70, fontSize: 11),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 20),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'HEALTH SCORE',
                      style: TextStyle(
                        color: Colors.white70,
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 1,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      data!.status,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 22,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '$score/100 overall',
                      style: const TextStyle(color: Colors.white70, fontSize: 13),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          ...components.map((c) => Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(
                  children: [
                    SizedBox(
                      width: 72,
                      child: Text(
                        c.$1,
                        style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    Expanded(
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(4),
                        child: LinearProgressIndicator(
                          value: c.$2 / 20.0,
                          minHeight: 6,
                          color: Colors.white,
                          backgroundColor: Colors.white.withValues(alpha: 0.25),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      '${c.$2}/20',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              )),
        ],
      ),
    );
  }
}

// ── Health Status (BMI) Card ──────────────────────────────────────────────────

class _HealthStatusCard extends StatelessWidget {
  final HealthStatusModel? data;
  const _HealthStatusCard({this.data});

  @override
  Widget build(BuildContext context) {
    if (data == null) {
      return const _EmptyCard(
          label: 'BMI Status', icon: Icons.monitor_weight_rounded);
    }

    final tokens = context.appColors;
    final scheme = Theme.of(context).colorScheme;
    final bmi = data!.bmi;
    final cls = data!.classification ?? 'Unknown';

    final chipColor = cls == 'Healthy'
        ? scheme.primary
        : cls == 'Underweight'
            ? Colors.orange
            : cls == 'Overweight'
                ? Colors.deepOrange
                : Colors.red;

    return _BaseCard(
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'BMI STATUS',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: tokens.textSecondary,
                    letterSpacing: 1,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  bmi != null ? bmi.toStringAsFixed(1) : '—',
                  style: TextStyle(
                    fontSize: 36,
                    fontWeight: FontWeight.w900,
                    color: tokens.textPrimary,
                  ),
                ),
                const SizedBox(height: 8),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                  decoration: BoxDecoration(
                    color: chipColor.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    cls,
                    style: TextStyle(
                      color: chipColor,
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
          ),
          Column(
            children: [
              _BmiScaleBar(bmi: bmi, primaryColor: scheme.primary),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Under',
                      style:
                          TextStyle(fontSize: 9, color: tokens.textSecondary)),
                  const SizedBox(width: 20),
                  Text('Healthy',
                      style:
                          TextStyle(fontSize: 9, color: tokens.textSecondary)),
                  const SizedBox(width: 20),
                  Text('Over',
                      style:
                          TextStyle(fontSize: 9, color: tokens.textSecondary)),
                  const SizedBox(width: 20),
                  Text('Obese',
                      style:
                          TextStyle(fontSize: 9, color: tokens.textSecondary)),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _BmiScaleBar extends StatelessWidget {
  final double? bmi;
  final Color primaryColor;
  const _BmiScaleBar({this.bmi, required this.primaryColor});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        _seg(Colors.orange, bmi != null && bmi! < 18.5),
        const SizedBox(width: 3),
        _seg(primaryColor, bmi != null && bmi! >= 18.5 && bmi! < 25),
        const SizedBox(width: 3),
        _seg(Colors.deepOrange, bmi != null && bmi! >= 25 && bmi! < 30),
        const SizedBox(width: 3),
        _seg(Colors.red, bmi != null && bmi! >= 30),
      ],
    );
  }

  Widget _seg(Color color, bool active) => Container(
        width: 34,
        height: 10,
        decoration: BoxDecoration(
          color: active ? color : color.withValues(alpha: 0.25),
          borderRadius: BorderRadius.circular(5),
        ),
      );
}

// ── Goal Progress Card ────────────────────────────────────────────────────────

class _GoalProgressCard extends StatelessWidget {
  final GoalProgressModel? data;
  const _GoalProgressCard({this.data});

  @override
  Widget build(BuildContext context) {
    if (data == null) {
      return const _EmptyCard(label: 'Goal Progress', icon: Icons.flag_rounded);
    }

    final tokens = context.appColors;
    final scheme = Theme.of(context).colorScheme;
    final pct = data!.completionPercent;
    final remaining = data!.remainingKg;

    return _BaseCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'GOAL PROGRESS',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: tokens.textSecondary,
                  letterSpacing: 1,
                ),
              ),
              if (data!.goal != null)
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: scheme.primary.withValues(alpha: 0.10),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    data!.goal!,
                    style: TextStyle(
                      color: scheme.primary,
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              _StatCell(
                label: 'Current',
                value: data!.currentWeightKg != null
                    ? '${data!.currentWeightKg!.toStringAsFixed(1)} kg'
                    : '—',
              ),
              _StatCell(
                label: 'Target',
                value: data!.targetWeightKg != null
                    ? '${data!.targetWeightKg!.toStringAsFixed(1)} kg'
                    : '—',
              ),
              _StatCell(
                label: 'Remaining',
                value: remaining != null
                    ? '${remaining.abs().toStringAsFixed(1)} kg'
                    : '—',
              ),
              _StatCell(label: 'Done', value: '$pct%', highlight: true),
            ],
          ),
          const SizedBox(height: 16),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: pct / 100.0,
              minHeight: 10,
              color: scheme.primary,
              backgroundColor: scheme.primary.withValues(alpha: 0.12),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Period Selector ───────────────────────────────────────────────────────────

class _PeriodSelector extends StatelessWidget {
  final int selected;
  final void Function(int) onSelect;
  const _PeriodSelector({required this.selected, required this.onSelect});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    const options = [7, 30, 90];

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: options.map((d) {
        final active = selected == d;
        return GestureDetector(
          onTap: () => onSelect(d),
          child: Container(
            margin: const EdgeInsets.only(left: 6),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: active
                  ? scheme.primary
                  : scheme.primary.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              '${d}d',
              style: TextStyle(
                color: active ? Colors.white : scheme.primary,
                fontSize: 12,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        );
      }).toList(),
    );
  }
}

// ── Nutrition Card ────────────────────────────────────────────────────────────

class _NutritionCard extends StatelessWidget {
  final NutritionProgressModel? data;
  const _NutritionCard({this.data});

  @override
  Widget build(BuildContext context) {
    if (data == null) {
      return const _EmptyCard(
          label: 'Nutrition', icon: Icons.restaurant_rounded);
    }

    final tokens = context.appColors;
    final scheme = Theme.of(context).colorScheme;
    final pct = data!.calorieAchievementPercent;

    return _BaseCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              _IconCircle(icon: Icons.restaurant_rounded, color: scheme.primary),
              const SizedBox(width: 10),
              Text(
                'NUTRITION',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: tokens.textSecondary,
                  letterSpacing: 1,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                data!.avgDailyCalories.toStringAsFixed(0),
                style: TextStyle(
                  fontSize: 30,
                  fontWeight: FontWeight.w900,
                  color: tokens.textPrimary,
                ),
              ),
              const SizedBox(width: 4),
              Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Text(
                  '/ ${data!.targetCalories.toStringAsFixed(0)} kcal avg',
                  style:
                      TextStyle(fontSize: 13, color: tokens.textSecondary),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: LinearProgressIndicator(
              value: pct / 100.0,
              minHeight: 8,
              color: scheme.primary,
              backgroundColor: scheme.primary.withValues(alpha: 0.12),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _MiniTile(
                  label: 'Protein',
                  value: '${data!.avgProteinG.toStringAsFixed(0)}g',
                  color: Colors.blue,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _MiniTile(
                  label: 'Carbs',
                  value: '${data!.avgCarbsG.toStringAsFixed(0)}g',
                  color: Colors.orange,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ── Hydration Card ────────────────────────────────────────────────────────────

class _HydrationCard extends StatelessWidget {
  final HydrationProgressModel? data;
  const _HydrationCard({this.data});

  @override
  Widget build(BuildContext context) {
    if (data == null) {
      return const _EmptyCard(
          label: 'Hydration', icon: Icons.water_drop_rounded);
    }

    final tokens = context.appColors;
    final pct = data!.goalAchievementPercent;

    return _BaseCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const _IconCircle(icon: Icons.water_drop_rounded, color: Colors.blue),
          const SizedBox(height: 10),
          Text(
            'HYDRATION',
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: tokens.textSecondary,
              letterSpacing: 1,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            data!.avgDailyCups.toStringAsFixed(1),
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.w900,
              color: tokens.textPrimary,
            ),
          ),
          Text(
            '/ ${data!.dailyGoalCups} cups',
            style: TextStyle(fontSize: 12, color: tokens.textSecondary),
          ),
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: LinearProgressIndicator(
              value: pct / 100.0,
              minHeight: 8,
              color: Colors.blue,
              backgroundColor: Colors.blue.withValues(alpha: 0.12),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            '${data!.daysGoalMet}/${data!.days} days goal met',
            style: TextStyle(fontSize: 11, color: tokens.textSecondary),
          ),
        ],
      ),
    );
  }
}

// ── Activity Card ─────────────────────────────────────────────────────────────

class _ActivityCard extends StatelessWidget {
  final ActivityProgressModel? data;
  const _ActivityCard({this.data});

  @override
  Widget build(BuildContext context) {
    if (data == null) {
      return const _EmptyCard(
          label: 'Activity', icon: Icons.directions_run_rounded);
    }

    final tokens = context.appColors;
    final pct = data!.goalAchievementPercent;

    return _BaseCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const _IconCircle(
              icon: Icons.directions_run_rounded, color: Colors.deepOrange),
          const SizedBox(height: 10),
          Text(
            'ACTIVITY',
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: tokens.textSecondary,
              letterSpacing: 1,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            '${(data!.avgDailySteps / 1000).toStringAsFixed(1)}k',
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.w900,
              color: tokens.textPrimary,
            ),
          ),
          Text(
            '/ ${(data!.dailyGoalSteps / 1000).toStringAsFixed(0)}k steps',
            style: TextStyle(fontSize: 12, color: tokens.textSecondary),
          ),
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: LinearProgressIndicator(
              value: pct / 100.0,
              minHeight: 8,
              color: Colors.deepOrange,
              backgroundColor: Colors.deepOrange.withValues(alpha: 0.12),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            '${data!.daysGoalMet}/${data!.days} days goal met',
            style: TextStyle(fontSize: 11, color: tokens.textSecondary),
          ),
        ],
      ),
    );
  }
}

// ── Sleep Card ────────────────────────────────────────────────────────────────

class _SleepCard extends StatelessWidget {
  final SleepProgressModel? data;
  const _SleepCard({this.data});

  @override
  Widget build(BuildContext context) {
    if (data == null) {
      return const _EmptyCard(label: 'Sleep', icon: Icons.bedtime_rounded);
    }

    final tokens = context.appColors;
    final scheme = Theme.of(context).colorScheme;
    final label = data!.qualityLabel;
    final labelColor = label == 'Excellent'
        ? scheme.primary
        : label == 'Good'
            ? Colors.teal
            : label == 'Fair'
                ? Colors.orange
                : Colors.red;

    return _BaseCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  const _IconCircle(
                      icon: Icons.bedtime_rounded, color: Colors.indigo),
                  const SizedBox(width: 10),
                  Text(
                    'SLEEP',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: tokens.textSecondary,
                      letterSpacing: 1,
                    ),
                  ),
                ],
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: labelColor.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  label,
                  style: TextStyle(
                    color: labelColor,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                data!.avgSleepHours.toStringAsFixed(1),
                style: TextStyle(
                  fontSize: 34,
                  fontWeight: FontWeight.w900,
                  color: tokens.textPrimary,
                ),
              ),
              const SizedBox(width: 4),
              Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Text(
                  'hrs avg',
                  style:
                      TextStyle(fontSize: 13, color: tokens.textSecondary),
                ),
              ),
              const Spacer(),
              Text(
                'Quality: ${data!.qualityScore}/100',
                style: TextStyle(fontSize: 12, color: tokens.textSecondary),
              ),
            ],
          ),
          if (data!.trend.isNotEmpty) ...[
            const SizedBox(height: 16),
            _SleepTrendBars(trend: data!.trend),
          ],
        ],
      ),
    );
  }
}

class _SleepTrendBars extends StatelessWidget {
  final List<SleepDataPoint> trend;
  const _SleepTrendBars({required this.trend});

  @override
  Widget build(BuildContext context) {
    final tokens = context.appColors;
    final maxH =
        trend.map((p) => p.hours).reduce((a, b) => a > b ? a : b);
    const barMaxHeight = 44.0;

    return SizedBox(
      height: barMaxHeight + 20,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: trend.map((p) {
          final fraction =
              maxH > 0 ? (p.hours / maxH).clamp(0.0, 1.0) : 0.0;
          final good = p.hours >= 7 && p.hours <= 9;
          final label =
              p.date.length >= 10 ? p.date.substring(5, 10) : p.date;

          return Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 2),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Container(
                    height: barMaxHeight * fraction,
                    decoration: BoxDecoration(
                      color: good
                          ? Colors.indigo
                          : Colors.indigo.withValues(alpha: 0.35),
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    label,
                    style: TextStyle(
                        fontSize: 9, color: tokens.textSecondary),
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}

// ── Weekly Summary Card ───────────────────────────────────────────────────────

class _WeeklySummaryCard extends StatelessWidget {
  final WeeklySummaryModel? data;
  const _WeeklySummaryCard({this.data});

  @override
  Widget build(BuildContext context) {
    if (data == null) {
      return const _EmptyCard(
          label: 'Weekly Summary', icon: Icons.calendar_today_rounded);
    }

    return _BaseCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'WEEKLY SUMMARY',
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: context.appColors.textSecondary,
              letterSpacing: 1,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                  child: _StatCell(
                      label: 'Meal Streak',
                      value: '${data!.mealLoggingStreak} days',
                      highlight: true)),
              Expanded(
                  child: _StatCell(
                      label: 'Hydration Days',
                      value: '${data!.hydrationGoalDays}/7')),
              Expanded(
                  child: _StatCell(
                      label: 'Weekly Score',
                      value: '${data!.weeklyScore}',
                      highlight: true)),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                  child: _StatCell(
                      label: 'Avg Calories',
                      value:
                          '${data!.avgDailyCalories.toStringAsFixed(0)} kcal')),
              Expanded(
                  child: _StatCell(
                      label: 'Avg Steps',
                      value:
                          '${(data!.avgDailySteps / 1000).toStringAsFixed(1)}k')),
              Expanded(
                  child: _StatCell(
                      label: 'Avg Sleep',
                      value: '${data!.avgSleepHours.toStringAsFixed(1)} hrs')),
            ],
          ),
        ],
      ),
    );
  }
}

// ── Shared helpers ────────────────────────────────────────────────────────────

class _SectionLabel extends StatelessWidget {
  final String label;
  const _SectionLabel({required this.label});

  @override
  Widget build(BuildContext context) {
    return Text(
      label.toUpperCase(),
      style: TextStyle(
        fontSize: 11,
        fontWeight: FontWeight.w800,
        color: context.appColors.textSecondary,
        letterSpacing: 1.2,
      ),
    );
  }
}

class _BaseCard extends StatelessWidget {
  final Widget child;
  const _BaseCard({required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: context.appColors.cardSurface,
        borderRadius: BorderRadius.circular(22),
      ),
      child: child,
    );
  }
}

class _EmptyCard extends StatelessWidget {
  final String label;
  final IconData icon;
  const _EmptyCard({required this.label, required this.icon});

  @override
  Widget build(BuildContext context) {
    final tokens = context.appColors;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: tokens.cardSurface,
        borderRadius: BorderRadius.circular(22),
      ),
      child: Row(
        children: [
          Icon(icon, color: tokens.textSecondary, size: 28),
          const SizedBox(width: 14),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label,
                  style: TextStyle(
                      fontWeight: FontWeight.w700,
                      color: tokens.textPrimary)),
              Text('No data available',
                  style:
                      TextStyle(fontSize: 12, color: tokens.textSecondary)),
            ],
          ),
        ],
      ),
    );
  }
}

class _CardSkeleton extends StatelessWidget {
  final double height;
  const _CardSkeleton({required this.height});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: height,
      decoration: BoxDecoration(
        color: context.appColors.chipBackground,
        borderRadius: BorderRadius.circular(22),
      ),
    );
  }
}

class _StatCell extends StatelessWidget {
  final String label;
  final String value;
  final bool highlight;
  const _StatCell({
    required this.label,
    required this.value,
    this.highlight = false,
  });

  @override
  Widget build(BuildContext context) {
    final tokens = context.appColors;
    final scheme = Theme.of(context).colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label,
            style: TextStyle(fontSize: 11, color: tokens.textSecondary)),
        const SizedBox(height: 4),
        Text(
          value,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w800,
            color: highlight ? scheme.primary : tokens.textPrimary,
          ),
        ),
      ],
    );
  }
}

class _MiniTile extends StatelessWidget {
  final String label;
  final String value;
  final Color color;
  const _MiniTile(
      {required this.label, required this.value, required this.color});

  @override
  Widget build(BuildContext context) {
    final tokens = context.appColors;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Container(
            width: 4,
            height: 28,
            decoration:
                BoxDecoration(color: color, borderRadius: BorderRadius.circular(2)),
          ),
          const SizedBox(width: 8),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label,
                  style: TextStyle(
                      fontSize: 10,
                      color: color,
                      fontWeight: FontWeight.w700)),
              Text(value,
                  style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                      color: tokens.textPrimary)),
            ],
          ),
        ],
      ),
    );
  }
}

class _IconCircle extends StatelessWidget {
  final IconData icon;
  final Color color;
  const _IconCircle({required this.icon, required this.color});

  @override
  Widget build(BuildContext context) {
    return CircleAvatar(
      radius: 16,
      backgroundColor: color.withValues(alpha: 0.12),
      child: Icon(icon, size: 17, color: color),
    );
  }
}
