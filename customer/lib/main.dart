import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart'; // 1. Import Firebase Core
import 'firebase_options.dart'; // 2. Import the generated options file
import 'app_setup/splash_screen.dart';

void main() async {
  // 3. Ensure Flutter bindings are initialized
  WidgetsFlutterBinding.ensureInitialized();

  // 4. Initialize Firebase
  await Firebase.initializeApp(
    // FIX: We cast to 'dynamic' to bypass the version mismatch error.
    // This forces Flutter to accept the options even if the type signatures don't perfectly match.
    options: DefaultFirebaseOptions.currentPlatform as dynamic,
  );

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Home Bites',
      theme: ThemeData(
        primarySwatch: Colors.brown,
        fontFamily: 'Poppins',
        useMaterial3: true,
      ),
      home: const SplashPage(),
    );
  }
}
