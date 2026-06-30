import 'package:flutter/material.dart';

class LegalAboutPage extends StatelessWidget {
  const LegalAboutPage({super.key});

  @override
  Widget build(BuildContext context) {
    // 1. Updated Colors to match HomePage
    final Color mocha = const Color(0xFF6B4F4F);
    final Color beige = const Color(0xFFF5E8C7);
    final Color white = Colors.white;

    final List<Map<String, String>> policies = [
      {
        'title': 'Terms of Service',
        'content':
            'By using HomeBites, you agree to our terms regarding fair usage, content ownership, and community standards. Please read them carefully before continuing.',
      },
      {
        'title': 'Privacy Policy',
        'content':
            'Your privacy is important to us. We ensure that your personal data is securely stored, encrypted, and never shared with third parties without consent.',
      },
      {
        'title': 'Refund Policy',
        'content':
            'Refunds are available only within 24 hours of placing your order and are subject to our review and approval policies.',
      },
      {
        'title': 'About HomeBites',
        'content':
            'HomeBites is a platform connecting food lovers with talented home cooks. Our mission is to bring homemade happiness to every doorstep.',
      },
    ];

    return Scaffold(
      backgroundColor: beige,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: mocha,
        iconTheme: const IconThemeData(color: Colors.white), // White Back Arrow
        title: const Text(
          'Legal & About',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(18.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Our Policies',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: mocha,
              ),
            ),
            const SizedBox(height: 8),
            Divider(color: mocha.withOpacity(0.4), thickness: 1.2),
            const SizedBox(height: 8),

            // Policy List
            ...policies.map((policy) {
              return Container(
                margin: const EdgeInsets.symmetric(vertical: 6),
                decoration: BoxDecoration(
                  color: white,
                  borderRadius: BorderRadius.circular(14),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.brown.withOpacity(0.1),
                      offset: const Offset(0, 3),
                      blurRadius: 6,
                    ),
                  ],
                ),
                child: Theme(
                  data: Theme.of(context)
                      .copyWith(dividerColor: Colors.transparent),
                  child: ExpansionTile(
                    iconColor: mocha,
                    collapsedIconColor: mocha,
                    title: Text(
                      policy['title']!,
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        color: mocha,
                        fontSize: 16,
                      ),
                    ),
                    children: [
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                        child: Text(
                          policy['content']!,
                          style: TextStyle(
                            color: Colors.grey[800],
                            height: 1.5,
                            fontSize: 14,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }),

            const SizedBox(height: 25),
            Divider(color: mocha.withOpacity(0.4), thickness: 1),
            const SizedBox(height: 20),

            // Footer Section
            Center(
              child: Column(
                children: [
                  Image.asset(
                    'assets/images/logo.png', // Ensure you have a logo or remove this
                    height: 60,
                    errorBuilder: (c, e, s) =>
                        Icon(Icons.restaurant_menu, size: 60, color: mocha),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'HomeBites',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: mocha,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: white.withOpacity(0.6),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Text(
                      'HomeBites was created to make homemade meals easily accessible for everyone. '
                      'We believe in supporting local cooks and celebrating authentic flavors from every home. '
                      'Thank you for being part of our journey!',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Colors.grey[800],
                        height: 1.5,
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  Text(
                    "Version 1.0.0",
                    style:
                        TextStyle(color: mocha.withOpacity(0.6), fontSize: 12),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }
}
