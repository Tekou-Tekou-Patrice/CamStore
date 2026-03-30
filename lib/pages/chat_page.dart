import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:stomp_dart_client/stomp_dart_client.dart';
import '../models/user.dart';
import '../models/user_session.dart';

class ChatPage extends StatefulWidget {
  final User seller;
  final String productId;

  const ChatPage({super.key, required this.seller, required this.productId});

  @override
  State<ChatPage> createState() => _ChatPageState();
}

class _ChatPageState extends State<ChatPage> {
  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final List<Map<String, dynamic>> _messages = [];
  StompClient? stompClient;

  late String roomId;
  final String myName = UserSession.currentUser?.name ?? "Moi";
  final String myId = UserSession.currentUser?.id ?? "guest";

  @override
  void initState() {
    super.initState();
    // Création du canal privé unique pour ce produit et cet acheteur
    roomId = "${widget.productId}_$myId"; 
    _initWebSocket();
  }

  void _initWebSocket() {
    stompClient = StompClient(
      config: StompConfig(
        url: 'ws://localhost:8081/ws', // Remplace par l'IP de ton PC si test sur mobile
        onConnect: _onConnect,
        reconnectDelay: const Duration(seconds: 5),
        onWebSocketError: (error) => print("Serveur injoignable: $error"),
        stompConnectHeaders: {'host': '/'},
        webSocketConnectHeaders: {'host': '/'},
      ),
    );
    stompClient?.activate();
  }

  void _onConnect(StompFrame frame) {
    // S'abonner uniquement aux messages de cette discussion précise
    stompClient?.subscribe(
      destination: '/topic/$roomId',
      callback: (frame) {
        if (frame.body != null) {
          setState(() {
            _messages.add(json.decode(frame.body!));
          });
          _scrollToBottom();
        }
      },
    );

    // Dire au serveur qu'on est connecté à cette room
    stompClient?.send(
      destination: '/app/chat.addUser/$roomId',
      body: json.encode({'sender': myName, 'type': 'JOIN'}),
    );
  }

  void _sendMessage() {
    if (_messageController.text.trim().isNotEmpty) {
      stompClient?.send(
        destination: '/app/chat.sendMessage/$roomId',
        body: json.encode({
          'sender': myName,
          'content': _messageController.text.trim(),
          'type': 'CHAT',
        }),
      );
      _messageController.clear();
    }
  }

  void _scrollToBottom() {
    if (_scrollController.hasClients) {
      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    }
  }

  @override
  void dispose() {
    stompClient?.deactivate();
    _messageController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Chat avec ${widget.seller.name}")),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              controller: _scrollController,
              padding: const EdgeInsets.all(10),
              itemCount: _messages.length,
              itemBuilder: (context, index) {
                final msg = _messages[index];
                final bool isMe = msg['sender'] == myName;
                
                if (msg['type'] == 'JOIN') {
                  return Center(child: Text("${msg['sender']} a rejoint le chat", 
                         style: const TextStyle(fontSize: 10, color: Colors.grey)));
                }

                return Align(
                  alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
                  child: Container(
                    padding: const EdgeInsets.all(10),
                    margin: const EdgeInsets.symmetric(vertical: 4),
                    decoration: BoxDecoration(
                      color: isMe ? Colors.black : Colors.grey[200],
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      msg['content'] ?? "",
                      style: TextStyle(color: isMe ? Colors.white : Colors.black),
                    ),
                  ),
                );
              },
            ),
          ),
          _buildInput(),
        ],
      ),
    );
  }

  Widget _buildInput() {
    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: Row(
        children: [
          Expanded(child: TextField(controller: _messageController, decoration: const InputDecoration(hintText: "Message..."))),
          IconButton(icon: const Icon(Icons.send), onPressed: _sendMessage),
        ],
      ),
    );
  }
}