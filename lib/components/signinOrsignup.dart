import 'package:cam_market/pages/signUp.dart';
import 'package:cam_market/pages/signIn.dart';
import 'package:flutter/material.dart';

class Signinorsignup extends StatefulWidget {
  const Signinorsignup({super.key});

  @override
  State<Signinorsignup> createState() => _SigninorsignupState();
}

class _SigninorsignupState extends State<Signinorsignup> {
  bool showSignin = true;

  void toggle(){
    setState(() {
      showSignin =! showSignin;
    });
  }
  @override
  Widget build(BuildContext context) {
     if(showSignin){
      return Signin(
        onTap: toggle,
      );
     }else{
      return Signup(
        onTap: toggle,
      );
     }
  }
}