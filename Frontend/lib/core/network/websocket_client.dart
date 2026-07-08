import 'dart:convert';
import 'package:stomp_dart_client/stomp_dart_client.dart';
import '../constants/api_constants.dart';

typedef MessageCallback = void Function(Map<String, dynamic> message);
typedef ErrorCallback = void Function(String error);
typedef ConnectCallback = void Function();

class WebSocketClient {
  StompClient? _client;
  bool _isConnected = false;
  final Map<String, StompUnsubscribe?> _subscriptions = {};

  bool get isConnected => _isConnected;

  void connect({
    required String token,
    ConnectCallback? onConnect,
    ErrorCallback? onError,
  }) {
    final wsScheme = ApiConstants.baseUrl.startsWith('https') ? 'wss' : 'ws';
    final cleanBaseUrl = ApiConstants.baseUrl.replaceAll(RegExp(r'^https?://'), '');
    final url = '$wsScheme://$cleanBaseUrl/ws-chat/websocket?token=$token';

    _client = StompClient(
      config: StompConfig(
        url: url,
        onConnect: (frame) {
          _isConnected = true;
          onConnect?.call();
        },
        onDisconnect: (frame) {
          _isConnected = false;
        },
        onWebSocketError: (error) {
          _isConnected = false;
          onError?.call(error.toString());
        },
        onStompError: (frame) {
          onError?.call(frame.body ?? 'STOMP error');
        },
      ),
    );

    _client!.activate();
  }

  void subscribeToChat({
    required int conversationId,
    required MessageCallback onMessage,
  }) {
    final dest = ApiConstants.stompSubscribeDest(conversationId);
    _subscriptions[dest]?.call();
    final unsub = _client?.subscribe(
      destination: dest,
      callback: (frame) {
        if (frame.body != null) {
          final data = jsonDecode(frame.body!) as Map<String, dynamic>;
          onMessage(data);
        }
      },
    );
    _subscriptions[dest] = unsub;
  }

  void subscribeToErrors({
    required String email,
    required ErrorCallback onError,
  }) {
    final dest = ApiConstants.stompErrorDest(email);
    _subscriptions[dest]?.call();
    final unsub = _client?.subscribe(
      destination: dest,
      callback: (frame) {
        if (frame.body != null) {
          final data = jsonDecode(frame.body!) as Map<String, dynamic>;
          onError(data['error'] ?? 'Unknown error');
        }
      },
    );
    _subscriptions[dest] = unsub;
  }

  void sendMessage(Map<String, dynamic> message) {
    _client?.send(
      destination: ApiConstants.stompSendDest,
      body: jsonEncode(message),
    );
  }

  void unsubscribeAll() {
    for (final unsub in _subscriptions.values) {
      unsub?.call();
    }
    _subscriptions.clear();
  }

  void disconnect() {
    unsubscribeAll();
    _client?.deactivate();
    _isConnected = false;
  }
}
