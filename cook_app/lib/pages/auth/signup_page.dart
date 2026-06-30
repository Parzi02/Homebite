import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';

class SignUpPage extends StatefulWidget {
  const SignUpPage({super.key});

  @override
  State<SignUpPage> createState() => _SignUpPageState();
}

class _SignUpPageState extends State<SignUpPage> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  final _businessNameController =
      TextEditingController(); // Renamed for consistency
  bool _isLoading = false;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    _businessNameController.dispose();
    super.dispose();
  }

  Future<void> _signUp() async {
    if (_formKey.currentState!.validate()) {
      setState(() {
        _isLoading = true;
      });
      try {
        debugPrint("📝 Starting registration for: ${_emailController.text}");
        debugPrint("🏪 Kitchen name: ${_businessNameController.text}");

        await context.read<AuthProvider>().signUp(
          email: _emailController.text,
          password: _passwordController.text,
          businessName: _businessNameController.text
              .trim(), // Use businessName argument
        );

        // On success, AuthProvider has created both Auth user and Firestore entry.
        // We navigate back to the root, and AuthGate takes over to show Dashboard.
        if (!mounted) return;
        debugPrint("✅ Registration successful! Navigating to dashboard...");
        Navigator.of(context).popUntil((route) => route.isFirst);

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Registration successful! Welcome.'),
            backgroundColor: Color(0xFF8D6E63), // Accent color for success
          ),
        );
      } catch (e) {
        // Use the clean error message thrown by the AuthService via the Provider
        if (!mounted) return;

        debugPrint("❌ Registration Error: $e");
        final message = e.toString();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(message),
            backgroundColor: const Color(0xFFC62828), // Dark Red for error
          ),
        );
      } finally {
        if (mounted) {
          setState(() {
            _isLoading = false;
          });
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    // Define theme colors locally
    const mochaColor = Color(0xFF4E342E);
    const beigeColor = Color(0xFFF5F5DC);
    const accentColor = Color(0xFF8D6E63);

    return Scaffold(
      backgroundColor: beigeColor, // Beige background
      appBar: AppBar(
        title: const Text(
          'Register Your Kitchen',
          style: TextStyle(color: mochaColor, fontWeight: FontWeight.bold),
        ),
        elevation: 0,
        backgroundColor: Colors.transparent,
        iconTheme: const IconThemeData(color: mochaColor), // Back button color
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Icon(
                  Icons.storefront_rounded,
                  size: 60,
                  color: mochaColor,
                ),
                const SizedBox(height: 16),
                const Text(
                  'Join Our Platform',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.bold,
                    color: mochaColor,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Start managing your kitchen with ease.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 16,
                    color: accentColor,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 32),

                // Business Name Field
                TextFormField(
                  controller: _businessNameController,
                  cursorColor: mochaColor,
                  style: const TextStyle(color: mochaColor),
                  decoration: const InputDecoration(
                    labelText: 'Kitchen/Business Name', // Updated label
                    labelStyle: TextStyle(color: accentColor),
                    floatingLabelStyle: TextStyle(color: mochaColor),
                    filled: true,
                    fillColor: Colors.white54,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.all(Radius.circular(12)),
                      borderSide: BorderSide(color: accentColor),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.all(Radius.circular(12)),
                      borderSide: BorderSide(color: mochaColor, width: 2),
                    ),
                    prefixIcon: Icon(Icons.store_outlined, color: mochaColor),
                  ),
                  validator: (value) => (value == null || value.isEmpty)
                      ? 'Enter your kitchen name'
                      : null,
                ),
                const SizedBox(height: 16),

                // Email Field
                TextFormField(
                  controller: _emailController,
                  cursorColor: mochaColor,
                  style: const TextStyle(color: mochaColor),
                  decoration: const InputDecoration(
                    labelText: 'Email',
                    labelStyle: TextStyle(color: accentColor),
                    floatingLabelStyle: TextStyle(color: mochaColor),
                    filled: true,
                    fillColor: Colors.white54,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.all(Radius.circular(12)),
                      borderSide: BorderSide(color: accentColor),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.all(Radius.circular(12)),
                      borderSide: BorderSide(color: mochaColor, width: 2),
                    ),
                    prefixIcon: Icon(Icons.email_outlined, color: mochaColor),
                  ),
                  keyboardType: TextInputType.emailAddress,
                  validator: (value) => (value == null || !value.contains('@'))
                      ? 'Enter a valid email'
                      : null,
                ),
                const SizedBox(height: 16),

                // Password Field
                TextFormField(
                  controller: _passwordController,
                  cursorColor: mochaColor,
                  style: const TextStyle(color: mochaColor),
                  decoration: const InputDecoration(
                    labelText: 'Password (Min 6 characters)', // Hint added
                    labelStyle: TextStyle(color: accentColor),
                    floatingLabelStyle: TextStyle(color: mochaColor),
                    filled: true,
                    fillColor: Colors.white54,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.all(Radius.circular(12)),
                      borderSide: BorderSide(color: accentColor),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.all(Radius.circular(12)),
                      borderSide: BorderSide(color: mochaColor, width: 2),
                    ),
                    prefixIcon: Icon(Icons.lock_outline, color: mochaColor),
                  ),
                  obscureText: true,
                  validator: (value) => (value == null || value.length < 6)
                      ? 'Password must be at least 6 characters'
                      : null,
                ),
                const SizedBox(height: 16),

                // Confirm Password Field
                TextFormField(
                  controller: _confirmPasswordController,
                  cursorColor: mochaColor,
                  style: const TextStyle(color: mochaColor),
                  decoration: const InputDecoration(
                    labelText: 'Confirm Password',
                    labelStyle: TextStyle(color: accentColor),
                    floatingLabelStyle: TextStyle(color: mochaColor),
                    filled: true,
                    fillColor: Colors.white54,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.all(Radius.circular(12)),
                      borderSide: BorderSide(color: accentColor),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.all(Radius.circular(12)),
                      borderSide: BorderSide(color: mochaColor, width: 2),
                    ),
                    prefixIcon: Icon(Icons.lock_outline, color: mochaColor),
                  ),
                  obscureText: true,
                  validator: (value) {
                    if (value != _passwordController.text) {
                      return 'Passwords do not match';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 24),

                _isLoading
                    ? const Center(
                        child: CircularProgressIndicator(color: mochaColor),
                      )
                    : ElevatedButton(
                        onPressed: _signUp,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: mochaColor,
                          foregroundColor: beigeColor,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          elevation: 3,
                        ),
                        child: const Text(
                          'Register Kitchen',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                const SizedBox(height: 16),

                TextButton(
                  onPressed: () {
                    Navigator.pop(context);
                  },
                  child: RichText(
                    textAlign: TextAlign.center,
                    text: const TextSpan(
                      text: "Already have an account? ",
                      style: TextStyle(color: accentColor, fontSize: 15),
                      children: [
                        TextSpan(
                          text: "Log In",
                          style: TextStyle(
                            color: mochaColor,
                            fontWeight: FontWeight.bold,
                            decoration: TextDecoration.underline,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
