import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/storage/app_preferences.dart';
import '../../../core/services/health_service.dart';

import '../models/home_data_model.dart';
import '../services/home_service.dart';
import '../widgets/home_header.dart';
import '../widgets/calories_circle.dart';
import '../widgets/quick_actions.dart';
import '../widgets/hydration_card.dart';
import '../widgets/macros_card.dart';
import '../widgets/health_stats.dart';
import '../widgets/today_meals.dart';
import '../widgets/add_meal_sheet.dart';
import '../widgets/edit_meal_sheet.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late final int _goalCalories;

  HomeData? _homeData;
  bool _loading = true;
  String? _error;

  // ---------------------------------------------------------------------------
  // Lifecycle
  // ---------------------------------------------------------------------------

  @override
  void initState() {
    super.initState();
    _goalCalories = _computeGoalCalories();
    _loadHomeData();
  }

  // ---------------------------------------------------------------------------
  // Initialisation helpers
  // ---------------------------------------------------------------------------

  int _computeGoalCalories() {
    final user = AppPreferences.getUser();
    final bmr  = HealthService.calculateBMR(
      gender: user.gender,
      weight: user.weight,
      height: user.height,
      age:    user.age,
    );
    return HealthService.calculateCalories(lifestyle: user.lifestyle, bmr: bmr)
        .round();
  }

  // ---------------------------------------------------------------------------
  // Data fetching
  // ---------------------------------------------------------------------------

  Future<void> _loadHomeData() async {
    try {
      final data = await HomeService.instance.fetchHomeData();
      if (!mounted) return;
      setState(() {
        _homeData = data;
        _loading  = false;
        _error    = null;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _error   = 'Could not load data. Please try again.';
        _loading = false;
      });
    }
  }

  // ---------------------------------------------------------------------------
  // User interactions
  // ---------------------------------------------------------------------------

  void _onCupsSaved(int cups) {
    final data = _homeData;
    if (data == null) return;
    setState(() => _homeData = data.copyWith(waterCups: cups));
    _persistActivity(
      waterCups:  cups,
      steps:      data.steps,
      sleepHours: data.sleepHours,
    );
  }

  void _onSleepSaved(double hours) {
    final data = _homeData;
    if (data == null) return;
    setState(() => _homeData = data.copyWith(sleepHours: hours));
    _persistActivity(
      waterCups:  data.waterCups,
      steps:      data.steps,
      sleepHours: hours,
    );
  }

  void _onStepsSaved(int steps) {
    final data = _homeData;
    if (data == null) return;
    setState(() => _homeData = data.copyWith(steps: steps));
    _persistActivity(
      waterCups:  data.waterCups,
      steps:      steps,
      sleepHours: data.sleepHours,
    );
  }

  void _showAddMealSheet() {
    showAddMealSheet(context, onMealAdded: _loadHomeData);
  }

  void _onEditMeal(int id) {
    showEditMealSheet(context, mealId: id, onMealUpdated: _loadHomeData);
  }

  void _onDeleteMeal(HomeMeal meal) {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Delete meal?', style: TextStyle(fontWeight: FontWeight.w700)),
        content: RichText(
          text: TextSpan(
            style: TextStyle(color: ctx.appColors.textPrimary, fontSize: 14),
            children: [
              TextSpan(
                text: meal.name,
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
              const TextSpan(text: ' will be permanently removed from today\'s log.'),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () {
              Navigator.pop(ctx);
              _deleteMeal(meal.id);
            },
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  Future<void> _deleteMeal(int id) async {
    try {
      await HomeService.instance.deleteMeal(id);
      await _loadHomeData();
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Failed to delete meal. Please try again.')),
      );
    }
  }

  void _retry() {
    setState(() {
      _loading = true;
      _error   = null;
    });
    _loadHomeData();
  }

  Future<void> _onRefresh() async {
    setState(() {
      _loading = true;
      _error   = null;
    });
    await _loadHomeData();
  }

  Future<void> _persistActivity({
    required int    waterCups,
    required int    steps,
    required double sleepHours,
  }) async {
    try {
      await HomeService.instance.updateActivity(
        waterCups:  waterCups,
        steps:      steps,
        sleepHours: sleepHours,
      );
    } catch (_) {
      // Optimistic update already applied; fail silently
    }
  }

  // ---------------------------------------------------------------------------
  // Derived display values
  // ---------------------------------------------------------------------------

  int get _eatenCalories => _homeData?.totalCalories ?? 0;

  int get _remainingCalories =>
      (_goalCalories - _eatenCalories).clamp(0, _goalCalories);

  double get _caloriesProgress => _goalCalories > 0
      ? (_eatenCalories / _goalCalories).clamp(0.0, 1.0)
      : 0.0;

  // ---------------------------------------------------------------------------
  // Build
  // ---------------------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: switch (true) {
          _ when _loading          => _buildLoading(),
          _ when _error != null    => _buildError(),
          _                        => _buildContent(),
        },
      ),
    );
  }

  Widget _buildLoading() => const Center(child: CircularProgressIndicator());

  Widget _buildError() => Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(_error!, style: const TextStyle(color: Colors.grey)),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: _retry,
              child: const Text('Retry'),
            ),
          ],
        ),
      );

  Widget _buildContent() {
    final data = _homeData!;
    return RefreshIndicator(
      onRefresh: _onRefresh,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const HomeHeader(),
            const SizedBox(height: 26),
            Center(
              child: CaloriesCircle(
                remainingCalories: _remainingCalories,
                eatenCalories:     _eatenCalories,
                burnedCalories:    0,
                progress:          _caloriesProgress,
              ),
            ),
            const SizedBox(height: 26),
            QuickActions(onAddMeal: _showAddMealSheet),
            const SizedBox(height: 20),
            HydrationCard(
              initialCups: data.waterCups,
              onCupsSaved: _onCupsSaved,
            ),
            const SizedBox(height: 18),
            HealthStats(
              sleepHours:   data.sleepHours,
              steps:        data.steps,
              onSleepSaved: _onSleepSaved,
              onStepsSaved: _onStepsSaved,
            ),
            const SizedBox(height: 18),
            MacrosCard(
              proteinG: data.totalProteinG,
              carbsG:   data.totalCarbsG,
            ),
            const SizedBox(height: 20),
            TodayMeals(
              meals:    data.meals,
              onEdit:   _onEditMeal,
              onDelete: _onDeleteMeal,
            ),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }
}
