import 'package:chat_app_flutter/pages/login_page.dart';
import 'package:chat_app_flutter/pages/register_page.dart';
import 'package:flutter/material.dart';

class LoginOrRegister extends StatefulWidget {
  const LoginOrRegister({super.key});

  @override
  State<LoginOrRegister> createState() => _LoginOrRegisterState();
}

class _LoginOrRegisterState extends State<LoginOrRegister> {
// initially show loginpage
bool showLoginPage = true;

// toggle login & register
void togglePages(){
  setState(() {
    showLoginPage =!showLoginPage;
  });
}

  @override
  Widget build(BuildContext context) {
    if (showLoginPage){
      return LoginPage(
        onTap: togglePages,
      );
    }
    else{
      return RegisterPage(
        onTap: togglePages,
      );
    }
  }
}