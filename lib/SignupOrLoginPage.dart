import 'package:commerce_sample/LoginPage.dart';
import 'package:commerce_sample/SignupPage.dart';
import 'package:flutter/material.dart';

class SignUpLoginPage extends StatefulWidget {
  const SignUpLoginPage({super.key});

  @override
  State<SignUpLoginPage> createState() => _SignUpLoginPageState();
}

class _SignUpLoginPageState extends State<SignUpLoginPage> {
  int currentIndex = 0;
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        title: Text(currentIndex == 0 ? "Login" : "Sign Up"),
      ),
      body: currentIndex == 0 ? Loginpage() : SignUp(),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: currentIndex,
        selectedItemColor: Theme.of(context).colorScheme.primary,
        onTap: setCurrentIndex,
        items: <BottomNavigationBarItem>[
          BottomNavigationBarItem(
            icon: Icon(Icons.login),
            tooltip: "Login",
            label: "Login",
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.account_box),
            tooltip: "Register",
            label: "Sign up",
          ),
        ],
      ),
    );
  }

  void setCurrentIndex(int value) {
    setState(() {
      currentIndex = value;
    });
  }
}
