import 'dart:io';

import 'package:dio/dio.dart';

import '../../../core/services/api_constants.dart';
import '../models/ai_prediction.dart';

class AiScanService {
  AiScanService._();
  static final AiScanService instance = AiScanService._();

  final _dio = Dio(
    BaseOptions(
      baseUrl: ApiConstants.aiBaseUrl,
      connectTimeout: const Duration(seconds: 30),
      receiveTimeout: const Duration(seconds: 60),
    ),
  );

  Future<AiPrediction> predict(File imageFile) async {
    final form = FormData.fromMap({
      'file': await MultipartFile.fromFile(
        imageFile.path,
        filename: imageFile.path.split(Platform.pathSeparator).last,
      ),
    });
    final response = await _dio.post<Map<String, dynamic>>('/predict', data: form);
    final data = response.data!;

    if (data['status'] == 'error') {
      throw Exception(data['message'] ?? 'AI prediction failed');
    }
    return AiPrediction.fromJson(data);
  }

  Future<void> correct(File imageFile, String label) async {
    final form = FormData.fromMap({
      'file': await MultipartFile.fromFile(
        imageFile.path,
        filename: imageFile.path.split(Platform.pathSeparator).last,
      ),
      'label': label,
    });
    await _dio.post('/correct', data: form);
  }

  Future<List<String>> getCategories() async {
    final response = await _dio.get<Map<String, dynamic>>('/categories');
    final list = response.data!['categories'] as List;
    return list.cast<String>();
  }
}
