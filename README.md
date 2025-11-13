# Sistema de Notificações Assíncronas - Frontend Flutter

Este é o frontend Flutter para o sistema de notificações que se comunica com o backend através de APIs REST. O sistema permite enviar mensagens que são processadas assincronamente via RabbitMQ.

## Características Implementadas

- Interface para envio de notificações
- Padrão BLoC para gerenciamento de estado
- Injeção de dependências com GetIt
- Testes unitários para o repository
- Interface responsiva e intuitiva

## Arquitetura

```
lib/
├── main.dart                           # Ponto de entrada da aplicação
├── app/
    ├── data/
    │   ├── models/
    │   │   └── notificacao_model.dart   # Modelo de dados das notificações
    │   ├── repositories/
    │   │   └── notificacao_repository.dart # Comunicação com backend
    │   └── blocs/
    │       ├── notificacao_event.dart   # Eventos do BLoC
    │       ├── notificacao_state.dart   # Estados do BLoC
    │       └── notificacao_bloc.dart    # Lógica de negócio
    └── pages/
        └── home/
            ├── home_page.dart           # Interface principal
            └── home_page_binding.dart   # Configuração de dependências
```

## Funcionalidades

### 1. Envio de Notificações
- Campo de texto para inserir o conteúdo da mensagem
- Botão para envio que gera automaticamente um UUID para a mensagem
- Feedback imediato na interface mostrando status "AGUARDANDO_PROCESSAMENTO"

### 2. Acompanhamento de Status
- Lista em tempo real das notificações enviadas
- **WebSocket em tempo real** para atualizações instantâneas de status
- Fallback para polling caso o WebSocket falhe
- Status visuais com cores e ícones:
  - **AGUARDANDO_PROCESSAMENTO** (Laranja)
  - **PROCESSADO_SUCESSO** (Verde) 
  - **FALHA_PROCESSAMENTO** (Vermelho)

### 3. Gerenciamento de Estado

- Implementação do padrão BLoC (Business Logic Component)
- Estados bem definidos e imutáveis
- Eventos específicos para cada ação
- **Conexão WebSocket STOMP** para atualizações em tempo real
- Fallback para polling quando WebSocket não está disponível

## Configuração e Execução

### Pré-requisitos
- Flutter SDK 3.9.2+
- Dart 3.0+
- Backend rodando em `http://localhost:8080`

### Instalação

1. Clone o repositório
2. Instale as dependências:
```bash
flutter pub get
```

3. Execute a aplicação:
```bash
flutter run
```

### Testes

Execute os testes unitários:
```bash
# Todos os testes
flutter test

# Apenas testes do repository
flutter test test/app/data/repositories/notificacao_repository_test.dart
```

Para gerar novos mocks (se necessário):
```bash
dart run build_runner build
```

## API Endpoints Utilizados

### POST `/api/notificar`
Envia uma nova notificação para processamento.

**Request:**
```json
{
  "mensagemId": "uuid-v4-string",
  "conteudoMensagem": "Conteúdo da mensagem"
}
```

**Response:** `202 Accepted`

### GET `/api/notificacao/status/{mensagemId}`
Consulta o status de uma notificação específica.

**Response:**
```json
{
  "mensagemId": "uuid-v4-string",
  "conteudoMensagem": "Conteúdo da mensagem",
  "status": "PROCESSADO_SUCESSO|FALHA_PROCESSAMENTO|AGUARDANDO_PROCESSAMENTO",
  "timestamp": "2023-01-01T10:00:00.000Z"
}
```

## Dependências Principais

- `flutter_bloc: ^8.1.6` - Gerenciamento de estado
- `get_it: ^7.2.0` - Injeção de dependências
- `http: ^0.13.6` - Requisições HTTP
- `uuid: ^4.2.1` - Geração de UUIDs
- `equatable: ^2.0.5` - Comparação de objetos
- `stomp_dart_client: ^2.0.0` - Cliente STOMP para WebSocket
- `web_socket_channel: ^2.4.0` - Suporte a WebSocket

## Dependências de Desenvolvimento

- `mockito: ^5.4.2` - Mocks para testes
- `build_runner: ^2.4.6` - Geração de código

## Estrutura de Estados BLoC

### Estados
- `NotificacaoInitial` - Estado inicial
- `NotificacaoLoading` - Carregando
- `NotificacaoListState` - Lista de notificações com status de polling
- `NotificacaoError` - Estado de erro
- `NotificacaoEnviada` - Notificação enviada com sucesso

### Eventos  
- `EnviarNotificacaoEvent` - Enviar nova notificação
- `ConsultarStatusEvent` - Consultar status específico
- `AtualizarStatusNotificacaoEvent` - Atualizar status manualmente
