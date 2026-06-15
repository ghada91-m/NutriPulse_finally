import 'package:dio/dio.dart';

import '../../../core/services/api_service.dart';
import '../../../core/services/api_endpoints.dart';
import '../models/dietary_plan_model.dart';

class DietaryPlanService {
  final ApiService _apiService = ApiService();

  Future<MyPlanResponse> getMyPlan() async {
    try {
      final response = await _apiService.dio.get(ApiEndpoints.myPlan);
      return MyPlanResponse.fromJson(response.data as Map<String, dynamic>);
    } on DioException catch (e) {
      final data = e.response?.data;
      final msg = data is Map ? data['message'] as String? : null;
      throw Exception(msg ?? 'Failed to load your plan');
    }
  }

  Future<List<DietaryPlanSummary>> getAllPlans({String? goal}) async {
    try {
      final response = await _apiService.dio.get(
        ApiEndpoints.dietaryPlans,
        queryParameters: goal != null ? {'goal': goal} : null,
      );
      return (response.data as List)
          .map((p) => DietaryPlanSummary.fromJson(p as Map<String, dynamic>))
          .toList();
    } on DioException catch (e) {
      final data = e.response?.data;
      final msg = data is Map ? data['message'] as String? : null;
      throw Exception(msg ?? 'Failed to load plans');
    }
  }

  Future<MyPlanResponse> getPlanById(int id) async {
    try {
      final response =
          await _apiService.dio.get(ApiEndpoints.dietaryPlanById(id));
      return MyPlanResponse.fromJson(response.data as Map<String, dynamic>);
    } on DioException catch (e) {
      final data = e.response?.data;
      final msg = data is Map ? data['message'] as String? : null;
      throw Exception(msg ?? 'Failed to load plan details');
    }
  }

  Future<String> selectPlan(int id) async {
    try {
      final response =
          await _apiService.dio.post(ApiEndpoints.selectPlan(id));
      final data = response.data as Map<String, dynamic>;
      return data['message'] as String? ?? 'Plan selected successfully';
    } on DioException catch (e) {
      final data = e.response?.data;
      final msg = data is Map ? data['message'] as String? : null;
      throw Exception(msg ?? 'Failed to select plan');
    }
  }
}
