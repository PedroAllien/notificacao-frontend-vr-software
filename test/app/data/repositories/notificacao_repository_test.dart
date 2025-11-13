import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';
import 'package:notificacao_app/app/data/repositories/notificacao_repository.dart';

// Gerar mocks com: flutter packages pub run build_runner build
@GenerateMocks([http.Client])
import 'notificacao_repository_test.mocks.dart';

void main() {
  group('NotificacaoRepositoryImpl', () {
    late NotificacaoRepositoryImpl repository;
    late MockClient mockHttpClient;

    setUp(() {
      mockHttpClient = MockClient();
      repository = NotificacaoRepositoryImpl(
        baseUrl: 'http://localhost:8080',
        httpClient: mockHttpClient,
      );
    });

    group('enviarNotificacao', () {
      test(
        'deve retornar true quando a notificação é enviada com sucesso',
        () async {
          // Arrange
          final mensagemId = 'test-id-123';
          final conteudoMensagem = 'Mensagem de teste';

          when(
            mockHttpClient.post(
              Uri.parse('http://localhost:8080/api/notificar'),
              headers: {'Content-Type': 'application/json'},
              body: jsonEncode({
                'mensagemId': mensagemId,
                'conteudoMensagem': conteudoMensagem,
              }),
            ),
          ).thenAnswer((_) async => http.Response('', 202));

          // Act
          final result = await repository.enviarNotificacao(
            mensagemId: mensagemId,
            conteudoMensagem: conteudoMensagem,
          );

          // Assert
          expect(result, true);
          verify(
            mockHttpClient.post(
              Uri.parse('http://localhost:8080/api/notificar'),
              headers: {'Content-Type': 'application/json'},
              body: jsonEncode({
                'mensagemId': mensagemId,
                'conteudoMensagem': conteudoMensagem,
              }),
            ),
          ).called(1);
        },
      );

      test('deve retornar false quando o servidor retorna erro', () async {
        // Arrange
        final mensagemId = 'test-id-123';
        final conteudoMensagem = 'Mensagem de teste';

        when(
          mockHttpClient.post(
            Uri.parse('http://localhost:8080/api/notificar'),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({
              'mensagemId': mensagemId,
              'conteudoMensagem': conteudoMensagem,
            }),
          ),
        ).thenAnswer((_) async => http.Response('Error', 500));

        // Act
        final result = await repository.enviarNotificacao(
          mensagemId: mensagemId,
          conteudoMensagem: conteudoMensagem,
        );

        // Assert
        expect(result, false);
      });

      test('deve retornar false quando ocorre exceção', () async {
        // Arrange
        final mensagemId = 'test-id-123';
        final conteudoMensagem = 'Mensagem de teste';

        when(
          mockHttpClient.post(
            any,
            headers: anyNamed('headers'),
            body: anyNamed('body'),
          ),
        ).thenThrow(Exception('Erro de conexão'));

        // Act
        final result = await repository.enviarNotificacao(
          mensagemId: mensagemId,
          conteudoMensagem: conteudoMensagem,
        );

        // Assert
        expect(result, false);
      });
    });
  });
}
