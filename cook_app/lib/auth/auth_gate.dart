import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart' as fb;
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../main.dart'; // Import main.dart to access MainScaffold
import '../pages/auth/login_page.dart';

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    // We use listen: false because StreamBuilder handles the rebuilding for us.
    // We just need access to the stream instance.
    final authProvider = Provider.of<AuthProvider>(context, listen: false);

    return StreamBuilder<fb.User?>(
      stream: authProvider.authStateChanges,
      builder: (context, snapshot) {
        // 1. Loading State (Checking connection)
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            backgroundColor: Color(0xFFF5F5DC), // Beige Background
            body: Center(
              child: CircularProgressIndicator(
                color: Color(0xFF4E342E), // Mocha
              ),
            ),
          );
        }

        // 2. Error State (Safety check)
        if (snapshot.hasError) {
          return const Scaffold(
            backgroundColor: Color(0xFFF5F5DC),
            body: Center(
              child: Text(
                "Authentication Error. Please restart.",
                style: TextStyle(color: Color(0xFF4E342E)),
              ),
            ),
          );
        }

        final fb.User? user = snapshot.data;

        // 3. Not Logged In -> Go to Login
        if (user == null) {
          return const LoginPage();
        }

        // 4. Logged In -> Go to Main App (Dashboard + Nav)
        return const MainScaffold();
      },
    );
  }
}
