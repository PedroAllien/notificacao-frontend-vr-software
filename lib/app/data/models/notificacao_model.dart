import 'package:equatable/equatable.dart';

class NotificacaoModel extends Equatable {
  final String mensagemId;
  final String conteudoMensagem;
  final String status;
  final DateTime timestamp;

  const NotificacaoModel({
    required this.mensagemId,
    required this.conteudoMensagem,
    required this.status,
    required this.timestamp,
  });

  factory NotificacaoModel.fromJson(Map<String, dynamic> json) {
    return NotificacaoModel(
      mensagemId: json['mensagemId'] ?? '',
      conteudoMensagem: json['conteudoMensagem'] ?? '',
      status: json['status'] ?? 'AGUARDANDO_PROCESSAMENTO',
      timestamp: json['timestamp'] != null
          ? DateTime.parse(json['timestamp'])
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'mensagemId': mensagemId,
      'conteudoMensagem': conteudoMensagem,
      'status': status,
      'timestamp': timestamp.toIso8601String(),
    };
  }

  NotificacaoModel copyWith({
    String? mensagemId,
    String? conteudoMensagem,
    String? status,
    DateTime? timestamp,
  }) {
    return NotificacaoModel(
      mensagemId: mensagemId ?? this.mensagemId,
      conteudoMensagem: conteudoMensagem ?? this.conteudoMensagem,
      status: status ?? this.status,
      timestamp: timestamp ?? this.timestamp,
    );
  }

  @override
  List<Object?> get props => [mensagemId, conteudoMensagem, status, timestamp];
}

// Enum para os status das notificações
enum NotificacaoStatus {
  aguardandoProcessamento('AGUARDANDO_PROCESSAMENTO'),
  processadoSucesso('PROCESSADO_SUCESSO'),
  falhaProcessamento('FALHA_PROCESSAMENTO');

  const NotificacaoStatus(this.value);
  final String value;
}
