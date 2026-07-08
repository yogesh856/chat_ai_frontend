class ChatMessageRequest {
  final int? conversationId;
  final String content;
  final String apiKey;
  final String model;
  final List<int>? attachmentIds;

  ChatMessageRequest({
    this.conversationId,
    required this.content,
    required this.apiKey,
    required this.model,
    this.attachmentIds,
  });

  Map<String, dynamic> toJson() => {
        'conversationId': conversationId,
        'content': content,
        'apiKey': apiKey,
        'model': model,
        'attachmentIds': attachmentIds,
      };
}

class ChatMessageResponse {
  final int conversationId;
  final int messageId;
  final String sender;
  final String content;
  final List<String> attachmentUrls;
  final DateTime? timestamp;

  ChatMessageResponse({
    required this.conversationId,
    required this.messageId,
    required this.sender,
    required this.content,
    this.attachmentUrls = const [],
    this.timestamp,
  });

  factory ChatMessageResponse.fromJson(Map<String, dynamic> json) {
    return ChatMessageResponse(
      conversationId: json['conversationId'] as int,
      messageId: json['messageId'] as int,
      sender: json['sender'] as String,
      content: json['content'] as String,
      attachmentUrls: (json['attachmentUrls'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          [],
      timestamp: json['timestamp'] != null
          ? DateTime.parse(json['timestamp'] as String)
          : null,
    );
  }
}

class Conversation {
  final int id;
  final String title;
  final DateTime createdAt;

  Conversation({
    required this.id,
    required this.title,
    required this.createdAt,
  });

  factory Conversation.fromJson(Map<String, dynamic> json) {
    return Conversation(
      id: json['id'] as int,
      title: json['title'] as String? ?? 'New Chat',
      createdAt: DateTime.parse(json['createdAt'] as String),
    );
  }
}

// Local message model for UI
class ChatMessage {
  final int? id;
  final String content;
  final bool isUser;
  final DateTime timestamp;
  final List<String> attachmentUrls;
  final bool isLoading;

  ChatMessage({
    this.id,
    required this.content,
    required this.isUser,
    DateTime? timestamp,
    this.attachmentUrls = const [],
    this.isLoading = false,
  }) : timestamp = timestamp ?? DateTime.now();
}
