import '../../../core/services/api_service.dart';
import '../../../core/services/api_endpoints.dart';
import '../models/reminder_model.dart';

class ReminderService {
  static final _dio = ApiService().dio;

  static Future<List<ReminderModel>> getAll() async {
    final res = await _dio.get(ApiEndpoints.reminders);
    return (res.data as List)
        .map((e) => ReminderModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  static Future<ReminderModel> create(Map<String, dynamic> data) async {
    final res = await _dio.post(ApiEndpoints.reminders, data: data);
    return ReminderModel.fromJson(res.data as Map<String, dynamic>);
  }

  static Future<ReminderModel> update(int id, Map<String, dynamic> data) async {
    final res = await _dio.put(ApiEndpoints.reminderById(id), data: data);
    return ReminderModel.fromJson(res.data as Map<String, dynamic>);
  }

  static Future<void> toggle(int id) async {
    await _dio.patch(ApiEndpoints.reminderToggle(id));
  }

  static Future<void> delete(int id) async {
    await _dio.delete(ApiEndpoints.reminderById(id));
  }
}
