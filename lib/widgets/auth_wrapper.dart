import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import '../pages/login_page.dart';

class AuthWrapper extends StatelessWidget {
  final Widget authenticatedWidget;

  const AuthWrapper({super.key, required this.authenticatedWidget});

  @override
  Widget build(BuildContext context) {
    final AuthService authService = AuthService();

    return StreamBuilder<User?>(
      stream: authService.authStateChanges,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        if (snapshot.hasData && snapshot.data != null) {
          // User is signed in
          return authenticatedWidget;
        } else {
          // User is not signed in
          return const LoginPage();
        }
      },
    );
  }
}
