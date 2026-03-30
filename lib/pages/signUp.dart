import 'dart:convert';
import 'dart:io';

import 'package:cam_market/components/my_button.dart';
import 'package:cam_market/components/my_textfield.dart';
import 'package:cam_market/pages/signIn.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class Signup extends StatefulWidget {
  final void Function()? onTap;

  const Signup({super.key, required this.onTap});

  @override
  State<Signup> createState() => _SignupState();
}

class _SignupState extends State<Signup> {
  final TextEditingController nameController = TextEditingController();
  final TextEditingController surnameController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final TextEditingController confirmpwController = TextEditingController();
   File? avatarImage;
  bool isSeller = false;
Future<void> signUp() async {
  // 1. Vérification locale des mots de passe
  if (passwordController.text != confirmpwController.text) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Les mots de passe ne correspondent pas')),
    );
    return; // On arrête la fonction ici
  }

  // 2. Préparation de l'URL (Note: 10.0.2.2 si tu es sur émulateur Android)
  final url = Uri.parse("http://localhost:8081/api/user/signUp");

  try {
    final response = await http.post(
      url,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'name': nameController.text.trim(),
        'surname': surnameController.text.trim(),
        'email': emailController.text.trim(),
        'password': passwordController.text
      }),
    );

    if (response.statusCode == 200 || response.statusCode == 201) {
      // Inscription réussie -> Redirection vers Signin
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => Signin(onTap: widget.onTap)),
      );
    } else {
      // Erreur serveur (ex: email déjà utilisé)
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erreur lors de l\'inscription: ${response.body}')),
      );
    }
  } catch (e) {
    // Erreur de connexion au serveur
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Impossible de contacter le serveur')),
    );
  }
}

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.background,
      body: Center(
        child: SingleChildScrollView( 
          padding: const EdgeInsets.symmetric(horizontal: 25.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.shopping_cart_outlined, 
                size: 80, 
                color: Theme.of(context).colorScheme.primary,
              ),
              
              const SizedBox(height: 20),
        
              Text(
                "Bienvenue sur Cam Market",
                style: TextStyle(
                  color: Theme.of(context).colorScheme.primary,
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
              
              const SizedBox(height: 10),

              Text(
                "Créez votre compte pour commencer vos achats",
                style: TextStyle(
                  color: Theme.of(context).colorScheme.secondary,
                  fontSize: 14,
                ),
              ),
        
              const SizedBox(height: 40),
              

               MyTextfield(
                controller: nameController,
                hintText: 'Name',
                obscureText: false,
              ),
              const SizedBox(height: 15),
               MyTextfield(
                controller: surnameController,
                hintText: 'Surname',
                obscureText: false,
              ),
              const SizedBox(height: 15),
              MyTextfield(
                controller: emailController,
                hintText: 'Email',
                obscureText: false,
              ),
              const SizedBox(height: 15),
        
              MyTextfield(
                controller: passwordController,
                hintText: 'Mot de passe',
                obscureText: true,
              ),
        
              const SizedBox(height: 15),
              
              MyTextfield(
                controller: confirmpwController,
                hintText: 'Confirmer le mot de passe',
                obscureText: true,
              ),
        
              const SizedBox(height: 30),
        
              MyButton(
                text: 'CRÉER MON COMPTE',
                onTap: signUp
              ),
              
              const SizedBox(height: 25),

              
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    'Déjà client ? ',
                    style: TextStyle(color: Theme.of(context).colorScheme.primary),
                  ),
                  GestureDetector(
                    onTap: widget.onTap,
                    child: Text(
                      'Se connecter',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Theme.of(context).colorScheme.primary,
                      ),
                    ),
                  ),
                ],
              )
            ],
          ),
        ),
      ),
    );
  }
}