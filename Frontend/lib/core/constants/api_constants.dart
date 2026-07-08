class ApiConstants {
  ApiConstants._();

  static const String baseUrl = 'http://localhost:8080';

  // Auth endpoints
  static const String login = '/auth/login';
  static const String register = '/auth/register';

  // User endpoints
  static const String me = '/api/users/me';

  // Conversation endpoints
  static const String conversations = '/api/conversations';
  static String conversationMessages(int id) => '/api/conversations/$id/messages';
  static String deleteConversation(int id) => '/api/conversations/$id';

  // Attachment endpoints
  static const String uploadAttachment = '/api/attachments/upload';
  static String downloadAttachment(int id) => '/api/attachments/download/$id';

  // Admin endpoints
  static const String adminDashboard = '/admin/dashboard';

  // WebSocket
  static const String wsEndpoint = '/ws-chat';
  static String wsUrl(String token) => '$baseUrl$wsEndpoint?token=$token';
  static const String stompSendDest = '/app/chat.send';
  static String stompSubscribeDest(int conversationId) => '/topic/chat/$conversationId';
  static String stompErrorDest(String email) => '/topic/chat/error/$email';
}
