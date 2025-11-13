import 'package:get_it/get_it.dart';
import 'package:http/http.dart' as http;
import '../../data/repositories/notificacao_repository.dart';
import '../../data/services/websocket_service.dart';
import '../../data/blocs/notificacao_bloc.dart';
import '../../core/app_config.dart';

class HomePageBinding {
  static void init() {
    final getIt = GetIt.instance;

    // Registrar HTTP Client
    getIt.registerLazySingleton<http.Client>(() => http.Client());

    // Registrar WebSocket Service
    getIt.registerLazySingleton<WebSocketService>(() => WebSocketServiceImpl());

    // Registrar Repository
    getIt.registerLazySingleton<NotificacaoRepository>(
      () => NotificacaoRepositoryImpl(
        baseUrl: AppConfig.baseUrl,
        httpClient: getIt<http.Client>(),
      ),
    );

    // Registrar BLoC
    getIt.registerFactory<NotificacaoBloc>(
      () => NotificacaoBloc(
        repository: getIt<NotificacaoRepository>(),
        webSocketService: getIt<WebSocketService>(),
      ),
    );
  }

  static void dispose() {
    final getIt = GetIt.instance;
    if (getIt.isRegistered<NotificacaoBloc>()) {
      getIt.unregister<NotificacaoBloc>();
    }
    if (getIt.isRegistered<NotificacaoRepository>()) {
      getIt.unregister<NotificacaoRepository>();
    }
    if (getIt.isRegistered<WebSocketService>()) {
      getIt.unregister<WebSocketService>();
    }
    if (getIt.isRegistered<http.Client>()) {
      getIt.unregister<http.Client>();
    }
  }
}
