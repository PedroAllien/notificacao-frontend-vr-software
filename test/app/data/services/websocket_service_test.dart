import 'package:flutter_test/flutter_test.dart';
import 'package:notificacao_app/app/data/services/websocket_service.dart';
import 'package:notificacao_app/app/data/models/notificacao_model.dart';

void main() {
  group('WebSocketService', () {
    late WebSocketServiceImpl webSocketService;

    setUp(() {
      webSocketService = WebSocketServiceImpl();
    });

    tearDown(() {
      webSocketService.dispose();
    });

    test('deve inicializar com isConnected false', () {
      expect(webSocketService.isConnected, false);
    });

    test('deve fornecer stream de notificationUpdates', () {
      expect(
        webSocketService.notificationUpdates,
        isA<Stream<NotificacaoModel>>(),
      );
    });

    test('connect deve tentar estabelecer conexão WebSocket', () {
      // Este teste verifica se o método connect pode ser chamado sem erros
      // Em um ambiente de teste real, seria necessário um mock do STOMP client
      expect(() => webSocketService.connect(), returnsNormally);
    });

    test('disconnect deve desconectar o WebSocket', () {
      // Este teste verifica se o método disconnect pode ser chamado sem erros
      expect(() => webSocketService.disconnect(), returnsNormally);
      expect(webSocketService.isConnected, false);
    });

    test('dispose deve limpar recursos', () {
      // Este teste verifica se o método dispose pode ser chamado sem erros
      expect(() => webSocketService.dispose(), returnsNormally);
    });
  });
}
