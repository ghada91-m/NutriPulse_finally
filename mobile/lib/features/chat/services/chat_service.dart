import '../../../core/services/api_service.dart';
import '../../../core/services/api_endpoints.dart';
import '../models/chat_message_model.dart';

class ChatService {
  static final _dio = ApiService().dio;

  static Future<List<ChatMessageModel>> getMessages() async {
    final res = await _dio.get(ApiEndpoints.chatMessages);
    return (res.data as List)
        .map((e) => ChatMessageModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  static Future<ChatMessageModel> sendMessage(String content) async {
    final res = await _dio.post(
      ApiEndpoints.chatMessages,
      data: {'content': content},
    );
    return ChatMessageModel.fromJson(res.data as Map<String, dynamic>);
  }
}
