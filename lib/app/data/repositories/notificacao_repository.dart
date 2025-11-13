import 'dart:async';
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/notificacao_model.dart';

abstract class NotificacaoRepository {
  Future<bool> enviarNotificacao({
    required String mensagemId,
    required String conteudoMensagem,
  });

  Future<NotificacaoModel?> consultarStatusNotificacao(String mensagemId);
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

  @override
  Future<NotificacaoModel?> consultarStatusNotificacao(
    String mensagemId,
  ) async {
    try {
      final url = Uri.parse('$baseUrl/api/notificacao/status/$mensagemId');
      final response = await httpClient.get(
        url,
        headers: {'Content-Type': 'application/json'},
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return NotificacaoModel.fromJson(data);
      }
      return null;
    } catch (e) {
      return null;
    }
  }
}
