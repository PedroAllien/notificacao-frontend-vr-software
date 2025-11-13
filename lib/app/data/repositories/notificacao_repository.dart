import 'dart:async';
import 'dart:convert';
import 'package:http/http.dart' as http;

abstract class NotificacaoRepository {
  Future<bool> enviarNotificacao({
    required String mensagemId,
    required String conteudoMensagem,
  });
}

class NotificacaoRepositoryImpl implements NotificacaoRepository {
  final String baseUrl;
  final http.Client httpClient;

  NotificacaoRepositoryImpl({required this.baseUrl, required this.httpClient});

  @override
  Future<bool> enviarNotificacao({
    required String mensagemId,
    required String conteudoMensagem,
  }) async {
    try {
      final url = Uri.parse('$baseUrl/api/notificar');
      final response = await httpClient.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'mensagemId': mensagemId,
          'conteudoMensagem': conteudoMensagem,
        }),
      );

      return response.statusCode == 202; // Accepted
    } catch (e) {
      return false;
    }
  }
}
