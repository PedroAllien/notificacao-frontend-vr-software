import 'package:flutter/material.dart';
import '../data/models/notificacao_model.dart';

class NotificationTileWidget extends StatelessWidget {
  final NotificacaoModel notificacao;

  const NotificationTileWidget({super.key, required this.notificacao});

  @override
  Widget build(BuildContext context) {
    final statusColor = _getStatusColor(notificacao.status);
    final statusIcon = _getStatusIcon(notificacao.status);
    final statusText = _getStatusText(notificacao.status);

    return Card(
      margin: const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: statusColor.withOpacity(0.2),
          child: Icon(statusIcon, color: statusColor),
        ),
        title: Text(
          notificacao.conteudoMensagem,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 4),
            Row(
              children: [
                Icon(Icons.access_time, size: 14, color: Colors.grey[600]),
                const SizedBox(width: 4),
                Text(
                  '${notificacao.timestamp.day.toString().padLeft(2, '0')}/${notificacao.timestamp.month.toString().padLeft(2, '0')} '
                  '${notificacao.timestamp.hour.toString().padLeft(2, '0')}:${notificacao.timestamp.minute.toString().padLeft(2, '0')}',
                  style: TextStyle(color: Colors.grey[600], fontSize: 12),
                ),
              ],
            ),
            const SizedBox(height: 2),
            Text(
              'ID: ${notificacao.mensagemId.substring(0, 8)}...',
              style: TextStyle(
                color: Colors.grey[500],
                fontSize: 10,
                fontFamily: 'monospace',
              ),
            ),
          ],
        ),
        trailing: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: statusColor.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: statusColor.withOpacity(0.3)),
              ),
              child: Text(
                statusText,
                style: TextStyle(
                  color: statusColor,
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
        contentPadding: const EdgeInsets.all(12),
      ),
    );
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'AGUARDANDO_PROCESSAMENTO':
        return Colors.orange;
      case 'PROCESSADO_SUCESSO':
        return Colors.green;
      case 'FALHA_PROCESSAMENTO':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  IconData _getStatusIcon(String status) {
    switch (status) {
      case 'AGUARDANDO_PROCESSAMENTO':
        return Icons.hourglass_empty;
      case 'PROCESSADO_SUCESSO':
        return Icons.check_circle;
      case 'FALHA_PROCESSAMENTO':
        return Icons.error;
      default:
        return Icons.help;
    }
  }

  String _getStatusText(String status) {
    switch (status) {
      case 'AGUARDANDO_PROCESSAMENTO':
        return 'Aguardando Processamento';
      case 'PROCESSADO_SUCESSO':
        return 'Processado com Sucesso';
      case 'FALHA_PROCESSAMENTO':
        return 'Falha no Processamento';
      default:
        return 'Status Desconhecido';
    }
  }
}
