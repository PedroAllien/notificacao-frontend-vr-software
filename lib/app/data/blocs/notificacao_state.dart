import 'package:equatable/equatable.dart';
import '../models/notificacao_model.dart';

abstract class NotificacaoState extends Equatable {
  const NotificacaoState();

  @override
  List<Object> get props => [];
}

class NotificacaoInitial extends NotificacaoState {}

class NotificacaoLoading extends NotificacaoState {}

class NotificacaoListState extends NotificacaoState {
  final List<NotificacaoModel> notificacoes;
  final bool isPollingActive;
  final bool isWebSocketConnected;
  final String? errorMessage;

  const NotificacaoListState({
    required this.notificacoes,
    this.isPollingActive = false,
    this.isWebSocketConnected = false,
    this.errorMessage,
  });

  NotificacaoListState copyWith({
    List<NotificacaoModel>? notificacoes,
    bool? isPollingActive,
    bool? isWebSocketConnected,
    String? errorMessage,
  }) {
    return NotificacaoListState(
      notificacoes: notificacoes ?? this.notificacoes,
      isPollingActive: isPollingActive ?? this.isPollingActive,
      isWebSocketConnected: isWebSocketConnected ?? this.isWebSocketConnected,
      errorMessage: errorMessage,
    );
  }

  @override
  List<Object> get props => [
    notificacoes,
    isPollingActive,
    isWebSocketConnected,
  ];
}

class NotificacaoError extends NotificacaoState {
  final String message;

  const NotificacaoError({required this.message});

  @override
  List<Object> get props => [message];
}

class NotificacaoEnviada extends NotificacaoState {
  final NotificacaoModel notificacao;

  const NotificacaoEnviada({required this.notificacao});

  @override
  List<Object> get props => [notificacao];
}
