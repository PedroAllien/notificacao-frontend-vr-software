import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../data/blocs/notificacao_bloc.dart';
import '../data/blocs/notificacao_state.dart';
import 'notification_tile_widget.dart';

class NotificationListWidget extends StatelessWidget {
  const NotificationListWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Column(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.primary.withOpacity(0.1),
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(12),
                topRight: Radius.circular(12),
              ),
            ),
            child: const Row(
              children: [
                Text(
                  'Histórico de Notificações',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ],
            ),
          ),
          Expanded(
            child: BlocBuilder<NotificacaoBloc, NotificacaoState>(
              builder: (context, state) {
                if (state is NotificacaoListState) {
                  if (state.notificacoes.isEmpty) {
                    return const EmptyNotificationsWidget();
                  }

                  return ListView.builder(
                    padding: const EdgeInsets.all(8),
                    itemCount: state.notificacoes.length,
                    itemBuilder: (context, index) {
                      final notificacao = state.notificacoes[index];
                      return NotificationTileWidget(notificacao: notificacao);
                    },
                  );
                }

                return const Center(child: CircularProgressIndicator());
              },
            ),
          ),
        ],
      ),
    );
  }
}

class EmptyNotificationsWidget extends StatelessWidget {
  const EmptyNotificationsWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.inbox, size: 64, color: Colors.grey),
          SizedBox(height: 16),
          Text(
            'Nenhuma notificação enviada ainda',
            style: TextStyle(color: Colors.grey, fontSize: 16),
          ),
        ],
      ),
    );
  }
}
