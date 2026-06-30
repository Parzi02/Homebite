import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../pages/auth/login_page.dart';
import '../pages/dashboard_page.dart';

class SplashPage extends StatefulWidget {
  const SplashPage({super.key});

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _fadeAnim;

  @override
  void initState() {
    super.initState();

    // 1. Setup Animation
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    );
    _fadeAnim = CurvedAnimation(parent: _controller, curve: Curves.easeInOut);
    _controller.forward();

    // 2. Wait for animation + Check Auth
    Future.delayed(const Duration(seconds: 3), () {
      _checkAuthAndNavigate();
    });
  }

  // 3. Check User, Refresh Session, and Navigate
  Future<void> _checkAuthAndNavigate() async {
    final user = FirebaseAuth.instance.currentUser;
    Widget destination = const LoginPage(); // Default to login

    if (user != null) {
      try {
        // Vital for multi-app setups: Refresh the user session to ensure
        // they haven't been banned or deleted since last open.
        await user.reload();

        // TODO: In the future, you can add a check here to fetch the
        // 'cooks' Firestore collection to ensure this user is actually a cook.

        destination = const DashboardPage();
      } on FirebaseAuthException catch (e) {
        // If session is invalid (e.g. user deleted), force logout
        await FirebaseAuth.instance.signOut();
        debugPrint("Session invalid: ${e.message}");
        destination = const LoginPage();
      }
    }

    if (mounted) {
      Navigator.of(context).pushReplacement(
        PageRouteBuilder(
          transitionDuration: const Duration(milliseconds: 900),
          pageBuilder: (_, __, ___) => destination,
          transitionsBuilder: (_, animation, __, child) {
            return FadeTransition(
              opacity: animation,
              child: SlideTransition(
                position: Tween<Offset>(
                  begin: const Offset(0, 0.2),
                  end: Offset.zero,
                ).animate(animation),
                child: child,
              ),
            );
          },
        ),
      );
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5DC), // Beige Background
      body: FadeTransition(
        opacity: _fadeAnim,
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: const [
              Icon(
                Icons.restaurant_menu_rounded,
                size: 80,
                color: Color(0xFF4E342E), // Mocha Icon
              ),
              SizedBox(height: 20),
              Text(
                'Home Bites',
                style: TextStyle(
                  fontSize: 44,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF4E342E), // Mocha Text
                  letterSpacing: 1.2,
                ),
              ),
              SizedBox(height: 12),
              Text(
                'Where Every Meal Feels Like Home',
                style: TextStyle(
                  fontSize: 16,
                  color: Color(0xFF8D6E63), // Lighter Brown (Secondary)
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
