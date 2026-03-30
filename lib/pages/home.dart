import 'package:flutter/material.dart';
import 'package:cam_market/components/my_nav_bar.dart';
import 'package:cam_market/models/user.dart';
import 'package:cam_market/models/user_session.dart';
import 'package:cam_market/pages/cart_page.dart';
import 'package:cam_market/pages/chat.dart'; // Attention : ceci est ta liste de discussions
import 'package:cam_market/pages/dashboard.dart'; 
import 'package:cam_market/pages/explorer.dart';
import 'package:cam_market/pages/profil.dart';

class Home extends StatefulWidget {
  const Home({super.key});

  @override
  State<Home> createState() => _HomeState(); // Nom plus cohérent
}

class _HomeState extends State<Home> {
  int _selectedIndex = 0;

  void navigateBottomBar(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  // Utilisation d'un getter pour reconstruire les pages avec la session à jour
  List<Widget> get _pages => [
    const Dashboard(), // Ajout du "const" si possible
    const Explorer(),
    const CartPage(),
    const Chat(),
    Profil(
      seller: UserSession.currentUser ?? 
              User(id: 'guest', name: 'Invité', surname: '', email: '', password: ''), 
      sellerProducts: const [], 
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      bottomNavigationBar: MyNavBar(onTapChange: (index) => navigateBottomBar(index)),
      body: IndexedStack( // Utilise IndexedStack pour ne pas perdre l'état du scroll
        index: _selectedIndex,
        children: _pages,
      ),
    );
  }
}