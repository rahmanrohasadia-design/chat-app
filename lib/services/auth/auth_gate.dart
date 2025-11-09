import 'package:chat_app_flutter/services/auth/login_or_register.dart';
import 'package:chat_app_flutter/pages/home_page.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    return  Scaffold(
      body: StreamBuilder(
        stream: FirebaseAuth.instance.authStateChanges(),
        builder: (context,Snapshot){
         
          //user is logged in 
          if(Snapshot.hasData){
            return  HomePage();
          }
          //user is not logged in
          else{
          return const LoginOrRegister();
          }
        }
      ),
    );
  }
}