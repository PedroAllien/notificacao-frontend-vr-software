import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:notificacao_app/app/pages/home/home_page_binding.dart';
import '../../data/blocs/notificacao_bloc.dart';
import '../../data/blocs/notificacao_event.dart';
import '../../data/blocs/notificacao_state.dart';
import '../../widgets/notification_form_widget.dart';
import '../../widgets/notification_list_widget.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final TextEditingController _messageController = TextEditingController();
  late NotificacaoBloc _notificacaoBloc;

  @override
  void initState() {
    super.initState();
    HomePageBinding.init();
    _notificacaoBloc = GetIt.instance<NotificacaoBloc>();
  }

  @override
  void dispose() {
    _messageController.dispose();
    _notificacaoBloc.close();
    super.dispose();
  }

  void _enviarNotificacao() {
    final message = _messageController.text.trim();
    if (message.isNotEmpty) {
      _notificacaoBloc.add(EnviarNotificacaoEvent(conteudoMensagem: message));
      _messageController.clear();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Sistema de Notificações'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
      body: BlocProvider(
        create: (context) => _notificacaoBloc,
        child: BlocListener<NotificacaoBloc, NotificacaoState>(
          listener: (context, state) {
            if (state is NotificacaoError) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(state.message),
                  backgroundColor: Colors.red,
                ),
              );
            }
          },
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                NotificationFormWidget(
                  messageController: _messageController,
                  onSendPressed: _enviarNotificacao,
                ),
                const SizedBox(height: 16),
                const Expanded(child: NotificationListWidget()),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
