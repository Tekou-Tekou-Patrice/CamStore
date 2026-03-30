import 'dart:convert';

import 'package:cam_market/components/my_button.dart';
import 'package:cam_market/components/my_textfield.dart';
import 'package:cam_market/models/user.dart';
import 'package:cam_market/models/user_session.dart';
import 'package:cam_market/pages/home.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class Signin extends StatelessWidget {
  final TextEditingController message =TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final void Function()? onTap;

  Signin({super.key, required this.onTap});

  @override
  Widget build(BuildContext context) {
void mdp_oublier() {
  showDialog(
    context: context,
    builder: (context) => AlertDialog(
      backgroundColor: Theme.of(context).colorScheme.background,
      title: const Text(
        'Mot de passe oublié',
        textAlign: TextAlign.center,
        style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min, // Indispensable ici
        children: [
          const Text(
            "Entrez votre adresse email pour recevoir un code de récupération.",
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 14),
          ),
          const SizedBox(height: 20),
          MyTextfield(
            hintText: 'Votre Email', 
            obscureText: false, 
            controller: message,
          ),
          const SizedBox(height: 20),
          MyButton(
            text: 'ENVOYER LE CODE', 
            onTap: () {
              // Logique pour envoyer l'email ici
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text("Email envoyé !")),
              );
            },
          )
        ],
      ),
    ),
  );
}



  Future<void> signIn() async {
    final url = Uri.parse('http://localhost:8081/api/user/login');

    try {
      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'email': emailController.text,
          'password': passwordController.text
        }),
      );

      if (response.statusCode == 200) {
    
    var userData = jsonDecode(response.body);
    
    UserSession.currentUser = User.fromJson(userData);

  Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_)=>Home())
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Email ou mot de passe incorrect')),
        );
      }
    } catch (e) {
      print("Erreur : $e");
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Erreur de connexion au serveur')),
      );
    }
  }

    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.background,
      body: Center(
        child: SingleChildScrollView( 
          padding: const EdgeInsets.symmetric(horizontal: 25.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.lock_open_rounded,
                size: 80,
                color: Theme.of(context).colorScheme.primary,
              ),

              const SizedBox(height: 25),

              Text(
                'Bon retour parmi nous !',
                style: TextStyle(
                  color: Theme.of(context).colorScheme.primary,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 10),

              Text(
                'Connectez-vous pour continuer vos achats',
                style: TextStyle(
                  color: Theme.of(context).colorScheme.secondary,
                  fontSize: 14,
                ),
              ),

              const SizedBox(height: 50),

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

              const SizedBox(height: 10),

              
              Align(
                alignment: Alignment.centerRight,
                child: GestureDetector(
                  onTap: mdp_oublier,
                  child: Text(
                    "Mot de passe oublié ?",
                    style: TextStyle(color: Theme.of(context).colorScheme.primary),
                  ),
                ),
              ),

              const SizedBox(height: 25),

              MyButton(
                text: 'SE CONNECTER',
                onTap: signIn,
              ),

              const SizedBox(height: 25),

              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    'Pas encore membre ? ',
                    style: TextStyle(color: Theme.of(context).colorScheme.primary),
                  ),
                  GestureDetector(
                    onTap: onTap,
                    child: Text(
                      'S\'inscrire maintenant',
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