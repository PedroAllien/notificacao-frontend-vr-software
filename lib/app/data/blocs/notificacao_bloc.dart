import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:uuid/uuid.dart';
import '../models/notificacao_model.dart';
import '../repositories/notificacao_repository.dart';
import '../services/websocket_service.dart';
import 'notificacao_event.dart';
import 'notificacao_state.dart';

class NotificacaoBloc extends Bloc<NotificacaoEvent, NotificacaoState> {
  final NotificacaoRepository _repository;
  final WebSocketService _webSocketService;
  final List<NotificacaoModel> _notificacoes = [];
  Timer? _pollingTimer;
  StreamSubscription? _webSocketSubscription;

  NotificacaoBloc({
    required NotificacaoRepository repository,
    required WebSocketService webSocketService,
  }) : _repository = repository,
       _webSocketService = webSocketService,
       super(const NotificacaoListState(notificacoes: [])) {
    on<EnviarNotificacaoEvent>(_onEnviarNotificacao);
    on<ConsultarStatusEvent>(_onConsultarStatus);
    on<AtualizarStatusNotificacaoEvent>(_onAtualizarStatus);
    on<ConectarWebSocketEvent>(_onConectarWebSocket);
    on<DesconectarWebSocketEvent>(_onDesconectarWebSocket);
    on<NotificacaoRecebidaWebSocketEvent>(_onNotificacaoRecebidaWebSocket);

    // Conectar automaticamente ao WebSocket
    add(const ConectarWebSocketEvent());
  }

  Future<void> _onEnviarNotificacao(
    EnviarNotificacaoEvent event,
    Emitter<NotificacaoState> emit,
  ) async {
    try {
      final mensagemId = const Uuid().v4();

      // Criar notificação local imediatamente
      final novaNotificacao = NotificacaoModel(
        mensagemId: mensagemId,
        conteudoMensagem: event.conteudoMensagem,
        status: NotificacaoStatus.aguardandoProcessamento.value,
        timestamp: DateTime.now(),
      );

      _notificacoes.add(novaNotificacao);

      emit(
        NotificacaoListState(
          notificacoes: List.from(_notificacoes),
          isPollingActive: true,
        ),
      );

      // Enviar para o backend
      final sucesso = await _repository.enviarNotificacao(
        mensagemId: mensagemId,
        conteudoMensagem: event.conteudoMensagem,
      );

      if (!sucesso) {
        // Atualizar status para erro se falhou
        final index = _notificacoes.indexWhere(
          (n) => n.mensagemId == mensagemId,
        );
        if (index != -1) {
          _notificacoes[index] = _notificacoes[index].copyWith(
            status: NotificacaoStatus.falhaProcessamento.value,
          );

          emit(
            NotificacaoListState(
              notificacoes: List.from(_notificacoes),
              isPollingActive: true,
              errorMessage: 'Falha ao enviar notificação',
            ),
          );
        }
      }
      // Nota: O status será atualizado automaticamente via WebSocket
    } catch (e) {
      emit(NotificacaoError(message: 'Erro ao enviar notificação: $e'));
    }
  }

  Future<void> _onConsultarStatus(
    ConsultarStatusEvent event,
    Emitter<NotificacaoState> emit,
  ) async {
    try {
      final notificacaoAtualizada = await _repository
          .consultarStatusNotificacao(event.mensagemId);

      if (notificacaoAtualizada != null) {
        final index = _notificacoes.indexWhere(
          (n) => n.mensagemId == event.mensagemId,
        );
        if (index != -1) {
          _notificacoes[index] = notificacaoAtualizada;
          emit(
            NotificacaoListState(
              notificacoes: List.from(_notificacoes),
              isPollingActive: true,
            ),
          );
        }
      }
    } catch (e) {
      // Não emitir erro para falhas de polling, apenas continua
    }
  }

  void _onAtualizarStatus(
    AtualizarStatusNotificacaoEvent event,
    Emitter<NotificacaoState> emit,
  ) {
    final index = _notificacoes.indexWhere(
      (n) => n.mensagemId == event.mensagemId,
    );
    if (index != -1) {
      _notificacoes[index] = _notificacoes[index].copyWith(
        status: event.novoStatus,
      );

      emit(
        NotificacaoListState(
          notificacoes: List.from(_notificacoes),
          isPollingActive: _pollingTimer != null,
        ),
      );
    }
  }

  void _onConectarWebSocket(
    ConectarWebSocketEvent event,
    Emitter<NotificacaoState> emit,
  ) {
    try {
      _webSocketService.connect();

      // Escutar atualizações do WebSocket
      _webSocketSubscription = _webSocketService.notificationUpdates.listen(
        (notificacao) {
          add(NotificacaoRecebidaWebSocketEvent(notificacao: notificacao));
        },
        onError: (error) {
          // Error handling without logging
        },
      );

      // Verificar conexão periodicamente
      Timer.periodic(const Duration(seconds: 10), (timer) {
        if (state is NotificacaoListState) {
          final currentState = state as NotificacaoListState;
          final isConnected = _webSocketService.isConnected;

          if (currentState.isWebSocketConnected != isConnected) {
            emit(currentState.copyWith(isWebSocketConnected: isConnected));
          }
        }
      });

      if (state is NotificacaoListState) {
        final currentState = state as NotificacaoListState;
        emit(
          currentState.copyWith(
            isWebSocketConnected: _webSocketService.isConnected,
          ),
        );
      }
    } catch (e) {
      emit(NotificacaoError(message: 'Erro ao conectar WebSocket: $e'));
    }
  }

  void _onDesconectarWebSocket(
    DesconectarWebSocketEvent event,
    Emitter<NotificacaoState> emit,
  ) {
    _webSocketSubscription?.cancel();
    _webSocketSubscription = null;
    _webSocketService.disconnect();

    if (state is NotificacaoListState) {
      final currentState = state as NotificacaoListState;
      emit(currentState.copyWith(isWebSocketConnected: false));
    }
  }

  void _onNotificacaoRecebidaWebSocket(
    NotificacaoRecebidaWebSocketEvent event,
    Emitter<NotificacaoState> emit,
  ) {
    final notificacao = event.notificacao;
    final index = _notificacoes.indexWhere(
      (n) => n.mensagemId == notificacao.mensagemId,
    );

    if (index != -1) {
      // Atualizar notificação existente
      _notificacoes[index] = notificacao;
    } else {
      // Adicionar nova notificação que veio de outra fonte
      _notificacoes.add(notificacao);
    }

    if (state is NotificacaoListState) {
      final currentState = state as NotificacaoListState;
      emit(currentState.copyWith(notificacoes: List.from(_notificacoes)));

      // List updated via WebSocket
    }
  }

  @override
  Future<void> close() {
    _pollingTimer?.cancel();
    _webSocketSubscription?.cancel();
    _webSocketService.disconnect();
    return super.close();
  }
}
