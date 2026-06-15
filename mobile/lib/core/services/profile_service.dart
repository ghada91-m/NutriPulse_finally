import 'package:dio/dio.dart';
import 'api_endpoints.dart';
import 'api_service.dart';

class ProfileService {
  final ApiService _api = ApiService();

  Future<Map<String, dynamic>> updateProfile({
    required int gender,
    required int age,
    required double weightKg,
    required double heightCm,
    required int goal,
  }) async {
    try {
      final response = await _api.dio.put(
        ApiEndpoints.profile,
        data: {
          'gender': gender,
          'age': age,
          'weightKg': weightKg,
          'heightCm': heightCm,
          'goal': goal,
        },
      );
      return response.data as Map<String, dynamic>;
    } on DioException catch (e) {
      throw Exception(e.response?.data ?? 'Update failed');
    }
  }
}
