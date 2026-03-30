import 'package:flutter/material.dart';
import 'package:google_nav_bar/google_nav_bar.dart';
import 'package:flutter/cupertino.dart';

// ignore: must_be_immutable
class MyNavBar extends StatelessWidget {
  void Function(int)? onTapChange;
   MyNavBar({super.key,required this.onTapChange});

  @override
  Widget build(BuildContext context) {
    return Container(
      child: GNav(
        color: Colors.blueGrey,
        activeColor: Colors.grey.shade700,
        tabActiveBorder: Border.all(color: Colors.white),
        tabBackgroundColor: Colors.grey.shade100,
        mainAxisAlignment: MainAxisAlignment.center,
        onTabChange: (value)=>onTapChange!(value),
        tabs: [
        GButton(icon: CupertinoIcons.home,
        text: 'Home',
        ),
        GButton(icon: CupertinoIcons.search_circle,
        text: 'Explorer',
        ),  
        GButton(icon: CupertinoIcons.shopping_cart,
        text: 'Panier',
        ), GButton(icon: CupertinoIcons.chat_bubble,
        text: 'Messages',
        ),
        GButton(icon: CupertinoIcons.person,
        text: 'Profile',
        ),       
      ]),
    );
  }
}