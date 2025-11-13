import 'package:equatable/equatable.dart';
import '../models/notificacao_model.dart';

abstract class NotificacaoEvent extends Equatable {
  const NotificacaoEvent();

  @override
  List<Object> get props => [];
}

class EnviarNotificacaoEvent extends NotificacaoEvent {
  final String conteudoMensagem;

  const EnviarNotificacaoEvent({required this.conteudoMensagem});

  @override
  List<Object> get props => [conteudoMensagem];
}

class ConsultarStatusEvent extends NotificacaoEvent {
  final String mensagemId;

  const ConsultarStatusEvent({required this.mensagemId});

  @override
  List<Object> get props => [mensagemId];
}

class AtualizarStatusNotificacaoEvent extends NotificacaoEvent {
  final String mensagemId;
  final String novoStatus;

  const AtualizarStatusNotificacaoEvent({
    required this.mensagemId,
    required this.novoStatus,
  });

  @override
  List<Object> get props => [mensagemId, novoStatus];
}

class ConectarWebSocketEvent extends NotificacaoEvent {
  const ConectarWebSocketEvent();
}

class DesconectarWebSocketEvent extends NotificacaoEvent {
  const DesconectarWebSocketEvent();
}

class NotificacaoRecebidaWebSocketEvent extends NotificacaoEvent {
  final NotificacaoModel notificacao;

  const NotificacaoRecebidaWebSocketEvent({required this.notificacao});

  @override
  List<Object> get props => [notificacao];
}
