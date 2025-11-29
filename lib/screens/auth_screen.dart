import 'package:flutter/material.dart';

class AuthScreen extends StatelessWidget {
  final bool isLogin;
  const AuthScreen({super.key, required this.isLogin});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(isLogin ? 'Login' : 'Sign Up')),
      body: Center(
        child: Text(isLogin ? 'Form Login di sini' : 'Form Sign Up di sini'),
      ),
    );
  }
}
