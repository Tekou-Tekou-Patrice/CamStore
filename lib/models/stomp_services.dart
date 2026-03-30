import 'dart:convert';
import 'package:stomp_dart_client/stomp_dart_client.dart';

class StompService {
  StompClient? stompClient;
  final String socketUrl = 'ws://localhost:8080/ws'; // Remplace par ton IP si tu testes sur un vrai téléphone

  void connect(String conversationId, Function(Map<String, dynamic>) onMessageReceived) {
    stompClient = StompClient(
      config: StompConfig(
        url: socketUrl,
        onConnect: (frame) {
          print('Connecté au WebSocket');
          
          // S'abonner au topic de la conversation spécifique
          stompClient!.subscribe(
            destination: '/topic/messages/$conversationId',
            callback: (frame) {
              if (frame.body != null) {
                Map<String, dynamic> result = json.decode(frame.body!);
                onMessageReceived(result);
              }
            },
          );
        },
        onWebSocketError: (dynamic error) => print('Erreur WebSocket: $error'),
      ),
    );
    stompClient!.activate();
  }

  void sendMessage(String conversationId, Map<String, dynamic> messageData) {
    if (stompClient != null && stompClient!.connected) {
      stompClient!.send(
        destination: '/app/chat/$conversationId',
        body: json.encode(messageData),
      );
    }
  }

  void disconnect() {
    stompClient?.deactivate();
  }
}