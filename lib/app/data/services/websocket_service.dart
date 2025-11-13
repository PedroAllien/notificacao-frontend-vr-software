import 'dart:async';
import 'dart:convert';
import 'package:stomp_dart_client/stomp_dart_client.dart';
import '../models/notificacao_model.dart';
import '../../core/app_config.dart';

abstract class WebSocketService {
  void connect();
  void disconnect();
  Stream<NotificacaoModel> get notificationUpdates;
  bool get isConnected;
}

class WebSocketServiceImpl implements WebSocketService {
  StompClient? _stompClient;
  bool _isConnected = false;

  final StreamController<NotificacaoModel> _notificationController =
      StreamController<NotificacaoModel>.broadcast();

  @override
  Stream<NotificacaoModel> get notificationUpdates =>
      _notificationController.stream;

  @override
  bool get isConnected => _isConnected;

  @override
  void connect() {
    if (_stompClient != null && _isConnected) {
      return; // Já conectado
    }

    _stompClient = StompClient(
      config: StompConfig.sockJS(
        url:
            '${AppConfig.baseUrl}/ws/notificacoes', // Usando SockJS como no HTML
        onConnect: _onConnect,
        onDisconnect: _onDisconnect,
        onWebSocketError: _onWebSocketError,
        onStompError: _onStompError,
        // Configurações de reconexão
        reconnectDelay: const Duration(seconds: 5),
        heartbeatIncoming: const Duration(seconds: 4),
        heartbeatOutgoing: const Duration(seconds: 4),
      ),
    );

    _stompClient!.activate();
  }

  @override
  void disconnect() {
    if (_stompClient != null) {
      _stompClient!.deactivate();
      _stompClient = null;
    }
    _isConnected = false;
  }

  void _onConnect(StompFrame frame) {
    _isConnected = true;

    // Subscrever ao tópico de notificações (mesmo tópico do HTML)
    _stompClient!.subscribe(
      destination: '/topic/status',
      callback: _onNotificationReceived,
    );
  }

  void _onDisconnect(StompFrame frame) {
    _isConnected = false;
  }

  void _onWebSocketError(dynamic error) {
    _isConnected = false;
  }

  void _onStompError(StompFrame frame) {
    // Error handling can be implemented here if needed
  }

  void _onNotificationReceived(StompFrame frame) {
    try {
      if (frame.body != null) {
        final data = jsonDecode(frame.body!);
        final notificacao = NotificacaoModel.fromJson(data);
        _notificationController.add(notificacao);
      }
    } catch (e) {
      // Error handling - could emit error to stream if needed
    }
  }

  void dispose() {
    disconnect();
    _notificationController.close();
  }
}
