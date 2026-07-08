import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/network/websocket_client.dart';
import '../../../core/storage/secure_storage.dart';
import '../data/chat_models.dart';
import '../data/chat_repository.dart';

// Repository provider
final chatRepositoryProvider = Provider((ref) => ChatRepository());

// WebSocket client provider
final wsClientProvider = Provider((ref) => WebSocketClient());

// Conversations list
final conversationsProvider =
    AsyncNotifierProvider<ConversationsNotifier, List<Conversation>>(
  ConversationsNotifier.new,
);

class ConversationsNotifier extends AsyncNotifier<List<Conversation>> {
  @override
  Future<List<Conversation>> build() async {
    final repo = ref.read(chatRepositoryProvider);
    return repo.getConversations();
  }

  Future<void> refresh() async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() {
      final repo = ref.read(chatRepositoryProvider);
      return repo.getConversations();
    });
  }

  Future<void> deleteConversation(int id) async {
    final repo = ref.read(chatRepositoryProvider);
    await repo.deleteConversation(id);
    
    final activeId = ref.read(activeConversationIdProvider);
    if (activeId == id) {
      ref.read(chatProvider.notifier).clearMessages();
    }
    
    await refresh();
  }
}

// Active conversation ID
final activeConversationIdProvider = StateProvider<int?>((ref) => null);

// Chat messages state
class ChatState {
  final List<ChatMessage> messages;
  final bool isConnected;
  final bool isWaitingForAI;
  final String? error;

  const ChatState({
    this.messages = const [],
    this.isConnected = false,
    this.isWaitingForAI = false,
    this.error,
  });

  ChatState copyWith({
    List<ChatMessage>? messages,
    bool? isConnected,
    bool? isWaitingForAI,
    String? error,
  }) {
    return ChatState(
      messages: messages ?? this.messages,
      isConnected: isConnected ?? this.isConnected,
      isWaitingForAI: isWaitingForAI ?? this.isWaitingForAI,
      error: error,
    );
  }
}

final chatProvider = StateNotifierProvider<ChatNotifier, ChatState>(
  (ref) => ChatNotifier(ref),
);

class ChatNotifier extends StateNotifier<ChatState> {
  final Ref _ref;
  WebSocketClient? _wsClient;
  String? _currentEmail;

  ChatNotifier(this._ref) : super(const ChatState());

  Future<void> connectWebSocket() async {
    final token = await SecureStorage.getToken();
    _currentEmail = await SecureStorage.getEmail();
    if (token == null || _currentEmail == null) return;

    _wsClient = _ref.read(wsClientProvider);
    _wsClient!.connect(
      token: token,
      onConnect: () {
        state = state.copyWith(isConnected: true);
        // Subscribe to error topic
        _wsClient!.subscribeToErrors(
          email: _currentEmail!,
          onError: (error) {
            state = state.copyWith(
              isWaitingForAI: false,
              error: error,
            );
          },
        );
      },
      onError: (error) {
        state = state.copyWith(isConnected: false, error: error);
      },
    );
  }

  Future<void> loadMessages(int conversationId) async {
    try {
      final repo = _ref.read(chatRepositoryProvider);
      final responses = await repo.getMessages(conversationId);
      final messages = responses.map((r) => ChatMessage(
            id: r.messageId,
            content: r.content,
            isUser: r.sender == 'User',
            timestamp: r.timestamp ?? DateTime.now(),
            attachmentUrls: r.attachmentUrls,
          )).toList();
      state = state.copyWith(messages: messages, error: null);
    } catch (e) {
      state = state.copyWith(error: 'Failed to load messages');
    }
  }

  void clearMessages() {
    state = state.copyWith(messages: [], error: null);
    _ref.read(activeConversationIdProvider.notifier).state = null;
  }

  Future<void> sendMessage({
    required String content,
    required String apiKey,
    required String model,
  }) async {
    final conversationId = _ref.read(activeConversationIdProvider);

    // Add user message to UI
    final userMessage = ChatMessage(
      content: content,
      isUser: true,
    );
    state = state.copyWith(
      messages: [...state.messages, userMessage],
      isWaitingForAI: true,
      error: null,
    );

    // Build request
    final request = ChatMessageRequest(
      conversationId: conversationId,
      content: content,
      apiKey: apiKey,
      model: model,
    );

    // Subscribe to response for this conversation
    // For new conversations, we'll subscribe after we get the ID back
    if (conversationId != null && _wsClient != null) {
      _wsClient!.subscribeToChat(
        conversationId: conversationId,
        onMessage: _handleAIResponse,
      );
    }

    // Send via WebSocket
    _wsClient?.sendMessage(request.toJson());

    // For new conversations, we use a timer-based approach to handle the response
    if (conversationId == null) {
      // Subscribe to error to catch any issues
      // The response will come on the new conversation's topic
      // We need to poll for new conversations briefly
      _waitForNewConversation();
    }
  }

  void _handleAIResponse(Map<String, dynamic> data) {
    final response = ChatMessageResponse.fromJson(data);

    // Update conversation ID if it's new
    final currentId = _ref.read(activeConversationIdProvider);
    if (currentId == null) {
      _ref.read(activeConversationIdProvider.notifier).state =
          response.conversationId;
    }

    final aiMessage = ChatMessage(
      id: response.messageId,
      content: response.content,
      isUser: false,
      timestamp: response.timestamp ?? DateTime.now(),
      attachmentUrls: response.attachmentUrls,
    );

    state = state.copyWith(
      messages: [...state.messages, aiMessage],
      isWaitingForAI: false,
    );

    // Refresh conversation list
    _ref.read(conversationsProvider.notifier).refresh();
  }

  Future<void> _waitForNewConversation() async {
    // Poll for new conversations to get the ID
    await Future.delayed(const Duration(milliseconds: 500));
    try {
      final repo = _ref.read(chatRepositoryProvider);
      final conversations = await repo.getConversations();
      if (conversations.isNotEmpty) {
        final newId = conversations.first.id;
        _ref.read(activeConversationIdProvider.notifier).state = newId;
        _wsClient?.subscribeToChat(
          conversationId: newId,
          onMessage: _handleAIResponse,
        );
      }
    } catch (_) {}
  }

  void disconnect() {
    _wsClient?.disconnect();
    state = state.copyWith(isConnected: false);
  }

  @override
  void dispose() {
    disconnect();
    super.dispose();
  }
}

// Model configuration state
class ModelConfig {
  final String model;
  final String apiKey;
  final double temperature;
  final int maxTokens;
  final double topP;
  final bool streamResponses;
  final bool debugMode;

  const ModelConfig({
    this.model = 'anthropic/claude-3.5-sonnet',
    this.apiKey = '',
    this.temperature = 0.7,
    this.maxTokens = 4096,
    this.topP = 0.95,
    this.streamResponses = true,
    this.debugMode = false,
  });

  ModelConfig copyWith({
    String? model,
    String? apiKey,
    double? temperature,
    int? maxTokens,
    double? topP,
    bool? streamResponses,
    bool? debugMode,
  }) {
    return ModelConfig(
      model: model ?? this.model,
      apiKey: apiKey ?? this.apiKey,
      temperature: temperature ?? this.temperature,
      maxTokens: maxTokens ?? this.maxTokens,
      topP: topP ?? this.topP,
      streamResponses: streamResponses ?? this.streamResponses,
      debugMode: debugMode ?? this.debugMode,
    );
  }
}

final modelConfigProvider =
    StateNotifierProvider<ModelConfigNotifier, ModelConfig>(
  (ref) => ModelConfigNotifier(),
);

class ModelConfigNotifier extends StateNotifier<ModelConfig> {
  ModelConfigNotifier() : super(const ModelConfig()) {
    _loadSavedConfig();
  }

  Future<void> _loadSavedConfig() async {
    final apiKey = await SecureStorage.getApiKey();
    final model = await SecureStorage.getModel();
    if (apiKey != null || model != null) {
      state = state.copyWith(
        apiKey: apiKey ?? state.apiKey,
        model: model ?? state.model,
      );
    }
  }

  void updateModel(String model) {
    state = state.copyWith(model: model);
    SecureStorage.saveModel(model);
  }

  void updateApiKey(String apiKey) {
    state = state.copyWith(apiKey: apiKey);
    SecureStorage.saveApiKey(apiKey);
  }

  void updateTemperature(double temp) =>
      state = state.copyWith(temperature: temp);

  void updateMaxTokens(int tokens) =>
      state = state.copyWith(maxTokens: tokens);

  void updateTopP(double topP) => state = state.copyWith(topP: topP);

  void toggleStream() =>
      state = state.copyWith(streamResponses: !state.streamResponses);

  void toggleDebug() => state = state.copyWith(debugMode: !state.debugMode);

  void resetDefaults() {
    state = ModelConfig(apiKey: state.apiKey);
  }
}
