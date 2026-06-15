import 'package:dio/dio.dart';
import 'package:flutter/material.dart';

import '../services/progress_service.dart';
import '../../features/progress/models/health_score_model.dart';
import '../../features/progress/models/health_status_model.dart';
import '../../features/progress/models/goal_progress_model.dart';
import '../../features/progress/models/nutrition_progress_model.dart';
import '../../features/progress/models/hydration_progress_model.dart';
import '../../features/progress/models/activity_progress_model.dart';
import '../../features/progress/models/sleep_progress_model.dart';
import '../../features/progress/models/weekly_summary_model.dart';

class ProgressProvider extends ChangeNotifier {
  HealthScoreModel? scoreData;
  HealthStatusModel? statusData;
  GoalProgressModel? goalData;
  WeeklySummaryModel? weeklyData;
  List<String> coachData = [];

  NutritionProgressModel? nutritionData;
  HydrationProgressModel? hydrationData;
  ActivityProgressModel? activityData;
  SleepProgressModel? sleepData;

  bool staticLoading = false;
  bool periodLoading = false;
  List<String> errors = [];

  int _days = 7;
  int get days => _days;

  Future<void> loadAll() async {
    errors = [];
    await Future.wait([_loadStatic(), _loadPeriod(_days)]);
  }

  Future<void> refresh() => loadAll();

  Future<void> setDays(int days) async {
    if (_days == days) return;
    _days = days;
    await _loadPeriod(days);
  }

  Future<void> _loadStatic() async {
    staticLoading = true;
    notifyListeners();

    await Future.wait([
      _safe(() async { scoreData = await ProgressService.getHealthScore(); }, '/api/progress/summary'),
      _safe(() async { statusData = await ProgressService.getHealthStatus(); }, '/api/progress/health-status'),
      _safe(() async { goalData = await ProgressService.getGoalProgress(); }, '/api/progress/goal-progress'),
      _safe(() async { weeklyData = await ProgressService.getWeeklySummary(); }, '/api/progress/weekly-summary'),
      _safe(() async { coachData = await ProgressService.getAiCoach(); }, '/api/progress/ai-coach'),
    ]);

    staticLoading = false;
    notifyListeners();
  }

  Future<void> _loadPeriod(int days) async {
    periodLoading = true;
    notifyListeners();

    await Future.wait([
      _safe(() async { nutritionData = await ProgressService.getNutrition(days); }, '/api/progress/nutrition'),
      _safe(() async { hydrationData = await ProgressService.getHydration(days); }, '/api/progress/hydration'),
      _safe(() async { activityData = await ProgressService.getActivity(days); }, '/api/progress/activity'),
      _safe(() async { sleepData = await ProgressService.getSleep(days); }, '/api/progress/sleep'),
    ]);

    periodLoading = false;
    notifyListeners();
  }

  Future<void> _safe(Future<void> Function() fn, String endpoint) async {
    try {
      await fn();
    } catch (e) {
      final msg = _extractError(e, endpoint);
      errors = List.unmodifiable([...errors, msg]);
    }
  }

  String _extractError(Object e, String endpoint) {
    if (e is DioException) {
      final status = e.response?.statusCode ?? 0;
      if (status == 404) return '404: $endpoint not found — redeploy backend.';
      if (status == 401) return '401: Unauthorized — please log in again.';
      return '$status: ${e.message} ($endpoint)';
    }
    return 'Error loading $endpoint: $e';
  }
}

