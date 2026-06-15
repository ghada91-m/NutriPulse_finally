import 'package:dio/dio.dart';
import 'api_service.dart';
import 'api_endpoints.dart';
import '../../features/progress/models/health_score_model.dart';
import '../../features/progress/models/health_status_model.dart';
import '../../features/progress/models/goal_progress_model.dart';
import '../../features/progress/models/nutrition_progress_model.dart';
import '../../features/progress/models/hydration_progress_model.dart';
import '../../features/progress/models/activity_progress_model.dart';
import '../../features/progress/models/sleep_progress_model.dart';
import '../../features/progress/models/weekly_summary_model.dart';

class ProgressService {
  static final Dio _dio = ApiService().dio;

  static Future<HealthScoreModel> getHealthScore() async {
    final r = await _dio.get(ApiEndpoints.progressSummary);
    return HealthScoreModel.fromJson(r.data as Map<String, dynamic>);
  }

  static Future<HealthStatusModel> getHealthStatus() async {
    final r = await _dio.get(ApiEndpoints.progressHealthStatus);
    return HealthStatusModel.fromJson(r.data as Map<String, dynamic>);
  }

  static Future<GoalProgressModel> getGoalProgress() async {
    final r = await _dio.get(ApiEndpoints.progressGoal);
    return GoalProgressModel.fromJson(r.data as Map<String, dynamic>);
  }

  static Future<WeeklySummaryModel> getWeeklySummary() async {
    final r = await _dio.get(ApiEndpoints.progressWeekly);
    return WeeklySummaryModel.fromJson(r.data as Map<String, dynamic>);
  }

  static Future<List<String>> getAiCoach() async {
    final r = await _dio.get(ApiEndpoints.progressAiCoach);
    final data = r.data as Map<String, dynamic>;
    return List<String>.from(data['recommendations'] as List? ?? []);
  }

  static Future<NutritionProgressModel> getNutrition(int days) async {
    final r = await _dio.get(ApiEndpoints.progressNutrition(days));
    return NutritionProgressModel.fromJson(r.data as Map<String, dynamic>);
  }

  static Future<HydrationProgressModel> getHydration(int days) async {
    final r = await _dio.get(ApiEndpoints.progressHydration(days));
    return HydrationProgressModel.fromJson(r.data as Map<String, dynamic>);
  }

  static Future<ActivityProgressModel> getActivity(int days) async {
    final r = await _dio.get(ApiEndpoints.progressActivity(days));
    return ActivityProgressModel.fromJson(r.data as Map<String, dynamic>);
  }

  static Future<SleepProgressModel> getSleep(int days) async {
    final r = await _dio.get(ApiEndpoints.progressSleep(days));
    return SleepProgressModel.fromJson(r.data as Map<String, dynamic>);
  }
}
