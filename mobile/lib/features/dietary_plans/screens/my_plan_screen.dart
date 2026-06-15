import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';
import '../models/dietary_plan_model.dart';
import '../services/dietary_plan_service.dart';
import 'browse_plans_screen.dart';

class MyPlanScreen extends StatefulWidget {
  const MyPlanScreen({super.key});

  @override
  State<MyPlanScreen> createState() => _MyPlanScreenState();
}

class _MyPlanScreenState extends State<MyPlanScreen> {
  final _service = DietaryPlanService();

  MyPlanResponse? _plan;
  bool _loading = true;
  String? _error;
  int _dayIndex = 0;

  static const _dayLabels = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
  static const _dayFull = [
    'Monday', 'Tuesday', 'Wednesday',
    'Thursday', 'Friday', 'Saturday', 'Sunday',
  ];

  @override
  void initState() {
    super.initState();
    _dayIndex = DateTime.now().weekday - 1; // 1=Mon…7=Sun → 0-based
    _load();
  }

  Future<void> _load() async {
    setState(() { _loading = true; _error = null; });
    try {
      final plan = await _service.getMyPlan();
      if (mounted) {
        setState(() { _plan = plan; _loading = false; });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = e.toString().replaceFirst('Exception: ', '');
          _loading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.appColors;
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      body: Stack(
        children: [
          // Subtle tinted top wash
          Container(
            height: 220,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  scheme.primary.withValues(alpha: 0.10),
                  tokens.background,
                ],
              ),
            ),
          ),
          SafeArea(
            child: _loading
                ? Center(child: CircularProgressIndicator(color: scheme.primary))
                : _error != null
                    ? _buildError(tokens, scheme)
                    : _buildContent(tokens, scheme),
          ),
        ],
      ),
    );
  }

  Widget _buildError(AppColorTokens tokens, ColorScheme scheme) {
    final noplan = _error!.toLowerCase().contains('no plan');
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              noplan ? Icons.restaurant_menu : Icons.error_outline,
              size: 64,
              color: scheme.primary.withValues(alpha: 0.5),
            ),
            const SizedBox(height: 16),
            Text(
              noplan ? 'No Dietary Plan Yet' : 'Something went wrong',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w800,
                color: tokens.textPrimary,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              noplan
                  ? 'Complete your health profile to get a personalised plan, or tap the Profile tab below.'
                  : _error!,
              style: TextStyle(color: tokens.textSecondary, fontSize: 14),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: _load,
              child: Text(noplan ? 'Retry' : 'Try Again'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildContent(AppColorTokens tokens, ColorScheme scheme) {
    final plan = _plan!;
    final day = _dayFull[_dayIndex];
    final dayPlan = plan.weeklySchedule.firstWhere(
      (d) => d.day == day,
      orElse: () => DayPlanDto(day: day, meals: []),
    );

    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(child: _buildHeader(plan, tokens, scheme)),
        SliverToBoxAdapter(child: _buildDaySelector(tokens, scheme)),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          sliver: SliverList(
            delegate: SliverChildBuilderDelegate(
              (_, i) => _MealCard(meal: dayPlan.meals[i]),
              childCount: dayPlan.meals.length,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildHeader(MyPlanResponse plan, AppColorTokens tokens, ColorScheme scheme) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                'My Plan',
                style: TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.w900,
                  color: tokens.textPrimary,
                ),
              ),
              const Spacer(),
              _GoalChip(goal: plan.goal),
            ],
          ),
          const SizedBox(height: 12),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: tokens.cardSurface,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: tokens.border),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  plan.name,
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                    color: tokens.textPrimary,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  plan.description,
                  style: TextStyle(fontSize: 13, color: tokens.textSecondary),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Icon(Icons.local_fire_department_outlined,
                        size: 16, color: scheme.primary),
                    const SizedBox(width: 4),
                    Text(
                      '${plan.caloriesMin}–${plan.caloriesMax} kcal / day',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: tokens.textPrimary,
                      ),
                    ),
                    if (plan.assignedAt != null) ...[
                      const Spacer(),
                      Text(
                        'Since ${_fmtDate(plan.assignedAt!)}',
                        style: TextStyle(fontSize: 12, color: tokens.textSecondary),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Align(
            alignment: Alignment.centerRight,
            child: GestureDetector(
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const BrowsePlansScreen()),
              ),
              child: Text(
                'Browse Other Plans →',
                style: TextStyle(
                  color: scheme.primary,
                  fontWeight: FontWeight.w700,
                  fontSize: 13,
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }

  Widget _buildDaySelector(AppColorTokens tokens, ColorScheme scheme) {
    return SizedBox(
      height: 48,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: _dayLabels.length,
        separatorBuilder: (_, index) => const SizedBox(width: 8),
        itemBuilder: (context, i) {
          final active = i == _dayIndex;
          return GestureDetector(
            onTap: () => setState(() => _dayIndex = i),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
              decoration: BoxDecoration(
                color: active ? scheme.primary : tokens.cardSurface,
                borderRadius: BorderRadius.circular(14),
                border: active ? null : Border.all(color: tokens.border),
              ),
              child: Text(
                _dayLabels[i],
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: active ? Colors.white : tokens.textSecondary,
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  String _fmtDate(DateTime dt) {
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
    ];
    return '${months[dt.month - 1]} ${dt.day}';
  }
}

// ── Shared widgets ────────────────────────────────────────────────────────────

class _GoalChip extends StatelessWidget {
  final String goal;
  const _GoalChip({required this.goal});

  @override
  Widget build(BuildContext context) {
    final Color color;
    final String label;
    switch (goal) {
      case 'WeightLoss':
        color = Colors.orange;
        label = 'Weight Loss';
        break;
      case 'WeightGain':
        color = Colors.green;
        label = 'Weight Gain';
        break;
      default:
        color = Colors.blue;
        label = 'Maintenance';
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.35)),
      ),
      child: Text(
        label,
        style: TextStyle(color: color, fontWeight: FontWeight.w700, fontSize: 12),
      ),
    );
  }
}

class _MealCard extends StatelessWidget {
  final PlanMealDto meal;
  const _MealCard({required this.meal});

  static const _icons = <String, IconData>{
    'Breakfast': Icons.wb_sunny_outlined,
    'Lunch': Icons.lunch_dining_outlined,
    'Dinner': Icons.dinner_dining_outlined,
    'Snack': Icons.apple_outlined,
  };

  @override
  Widget build(BuildContext context) {
    final tokens = context.appColors;
    final scheme = Theme.of(context).colorScheme;
    final icon = _icons[meal.mealType] ?? Icons.restaurant_outlined;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: tokens.cardSurface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: tokens.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: tokens.chipBackground,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, size: 18, color: scheme.primary),
              ),
              const SizedBox(width: 10),
              Text(
                meal.mealType,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                  color: scheme.primary,
                  letterSpacing: 0.5,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            meal.name,
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: tokens.textPrimary,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            meal.description,
            style: TextStyle(fontSize: 13, color: tokens.textSecondary),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              _Stat(label: 'kcal', value: meal.estimatedCalories.toString()),
              const SizedBox(width: 16),
              _Stat(label: 'protein', value: '${meal.estimatedProteinG.toStringAsFixed(1)}g'),
              const SizedBox(width: 16),
              _Stat(label: 'carbs', value: '${meal.estimatedCarbsG.toStringAsFixed(1)}g'),
            ],
          ),
        ],
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  final String label;
  final String value;
  const _Stat({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    final tokens = context.appColors;
    return RichText(
      text: TextSpan(
        children: [
          TextSpan(
            text: value,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w800,
              color: tokens.textPrimary,
            ),
          ),
          TextSpan(
            text: ' $label',
            style: TextStyle(fontSize: 12, color: tokens.textSecondary),
          ),
        ],
      ),
    );
  }
}
