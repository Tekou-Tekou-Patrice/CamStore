import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../models/user.dart';
import '../models/user_session.dart';
import 'chat_page.dart';

class Chat extends StatefulWidget {
  const Chat({super.key});

  @override
  State<Chat> createState() => _ChatState();
}

class _ChatState extends State<Chat> {
  List<String> _rooms = [];
  bool _isLoading = true;
  
  // URL de ton API Spring Boot
  final String baseUrl = "http://localhost:8081/api/chat";

  @override
  void initState() {
    super.initState();
    _fetchMyConversations();
  }

  Future<void> _fetchMyConversations() async {
    final myName = UserSession.currentUser?.name;
    
    if (myName == null) {
      setState(() => _isLoading = false);
      return;
    }

    try {
      // Encode le nom (ex: Tekou) pour l'URL
      final String encodedName = Uri.encodeComponent(myName);
      final response = await http.get(Uri.parse("$baseUrl/rooms/$encodedName"));
      
      if (response.statusCode == 200) {
        setState(() {
          _rooms = List<String>.from(json.decode(response.body));
          _isLoading = false;
        });
      } else {
        // Affiche l'erreur exacte du serveur dans la console
        debugPrint("Erreur ${response.statusCode}: ${response.body}");
        setState(() => _isLoading = false);
      }
    } catch (e) {
      debugPrint("Erreur de connexion : $e");
      setState(() => _isLoading = false);
    }
  }

  String _formatRoomDisplay(String roomId) {
    final parts = roomId.split('_');
    if (parts.length < 2) return roomId;
    return "${parts[0]} (avec ${parts[1]})";
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Mes Messages", style: TextStyle(color: Colors.black)),
        centerTitle: true,
        backgroundColor: Colors.white,
        elevation: 0,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _rooms.isEmpty
              ? _buildEmptyState()
              : RefreshIndicator(
                  onRefresh: _fetchMyConversations,
                  child: ListView.builder(
                    itemCount: _rooms.length,
                    itemBuilder: (context, index) {
                      final roomId = _rooms[index];
                      final title = _formatRoomDisplay(roomId);

                      return ListTile(
                        leading: const CircleAvatar(child: Icon(Icons.person)),
                        title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
                        subtitle: const Text("Cliquez pour lire"),
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => ChatPage(
                                seller: User(id: "0", name: title, email: "", surname: "", password: ""),
                                productId: roomId, 
                              ),
                            ),
                          );
                        },
                      );
                    },
                  ),
                ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.speaker_notes_off, size: 60, color: Colors.grey),
          const SizedBox(height: 10),
          const Text("Aucune discussion trouvée", style: TextStyle(color: Colors.grey)),
          TextButton(onPressed: _fetchMyConversations, child: const Text("Actualiser"))
        ],
      ),
    );
  }
}