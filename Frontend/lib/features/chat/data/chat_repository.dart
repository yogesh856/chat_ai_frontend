import 'package:dio/dio.dart';
import '../../../core/constants/api_constants.dart';
import '../../../core/network/api_client.dart';
import 'chat_models.dart';

class ChatRepository {
  final Dio _dio = ApiClient().dio;

  Future<List<Conversation>> getConversations() async {
    final response = await _dio.get(ApiConstants.conversations);
    return (response.data as List)
        .map((json) => Conversation.fromJson(json as Map<String, dynamic>))
        .toList();
  }

  Future<List<ChatMessageResponse>> getMessages(int conversationId) async {
    final response = await _dio.get(
      ApiConstants.conversationMessages(conversationId),
    );
    return (response.data as List)
        .map((json) =>
            ChatMessageResponse.fromJson(json as Map<String, dynamic>))
        .toList();
  }

  Future<void> deleteConversation(int conversationId) async {
    await _dio.delete(ApiConstants.deleteConversation(conversationId));
  }
}
