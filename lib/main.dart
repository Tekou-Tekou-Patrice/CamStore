import 'package:cam_market/components/signinOrsignup.dart';
import 'package:cam_market/pages/cart.dart';
import 'package:cam_market/pages/signIn.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

void main() {
  runApp(
    ChangeNotifierProvider(
      create: (context) => Cart(),
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'CamMarket',
      initialRoute: '/',
      routes: {
        '/': (context) => Signinorsignup(),
        '/login': (context) =>  Signin(onTap: () {  },),
        // ... tes autres routes
      },
    );
  }
}