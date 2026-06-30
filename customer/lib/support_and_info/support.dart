import 'package:flutter/material.dart';
import '../home_and_browse/homepage.dart'; // Ensure correct import for Home navigation

class SupportFaqPage extends StatelessWidget {
  const SupportFaqPage({super.key});

  @override
  Widget build(BuildContext context) {
    // Unified Color Palette matching the rest of the app
    final Color mocha = const Color(0xFF6B4F4F);
    final Color beige = const Color(0xFFF5E8C7);
    final Color coffee = const Color(0xFF4B2E05);

    final List<Map<String, String>> faqs = [
      {
        'q': 'How do I track my order?',
        'a':
            'You can track your order live on the Order History page. The status updates in real-time as the cook prepares your meal.',
      },
      {
        'q': 'What is Pooling?',
        'a':
            'Pooling allows you to join forces with neighbors to order from the same cook. This helps save on delivery costs and builds community!',
      },
      {
        'q': 'How do I contact a cook?',
        'a':
            'Go to the Cook Details page and click "Chat with Cook" to start a direct conversation about your preferences or allergies.',
      },
      {
        'q': 'Can I cancel an order?',
        'a':
            'Cancellations are allowed only if the status is still "Pending". Once "Preparing" has started, cancellations are not accepted.',
      },
    ];

    return Scaffold(
      backgroundColor: beige,
      appBar: AppBar(
        backgroundColor: mocha,
        elevation: 0,
        title: const Text(
          'Support & FAQ',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        centerTitle: true,
        iconTheme: const IconThemeData(color: Colors.white),
        actions: [
          IconButton(
            icon: const Icon(Icons.home),
            onPressed: () {
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (context) => const HomePage()),
              );
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Text(
              'Common Questions',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: coffee,
              ),
            ),
            const SizedBox(height: 10),

            // FAQ List
            ...faqs.map((faq) {
              return Container(
                margin: const EdgeInsets.symmetric(vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.grey.withOpacity(0.1),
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
                    collapsedIconColor: coffee,
                    title: Text(
                      faq['q']!,
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        color: coffee,
                        fontSize: 16,
                      ),
                    ),
                    children: [
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                        child: Text(
                          faq['a']!,
                          style: TextStyle(
                            color: Colors.grey[800],
                            height: 1.5,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }),

            const SizedBox(height: 30),
            Divider(color: coffee.withOpacity(0.2)),
            const SizedBox(height: 20),

            Text(
              'Need More Help?',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: coffee,
              ),
            ),
            const SizedBox(height: 15),

            // Contact Options
            _supportTile(
              icon: Icons.chat_bubble_outline,
              title: 'Live Support Chat',
              subtitle: 'Chat with our support team.',
              color: mocha,
              onTap: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                      content: Text("Connecting to support agent...")),
                );
              },
            ),
            _supportTile(
              icon: Icons.phone,
              title: 'Call Us',
              subtitle: '+1 800-555-HOME',
              color: Colors.brown,
              onTap: () {},
            ),
            _supportTile(
              icon: Icons.email_outlined,
              title: 'Email Support',
              subtitle: 'help@homebites.com',
              color: Colors.orange[800]!,
              onTap: () {},
            ),

            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Widget _supportTile({
    required IconData icon,
    required String title,
    required String subtitle,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Card(
      elevation: 2,
      color: Colors.white,
      margin: const EdgeInsets.symmetric(vertical: 8),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: color.withOpacity(0.1),
          child: Icon(icon, color: color),
        ),
        title: Text(
          title,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Text(subtitle),
        trailing: const Icon(Icons.chevron_right, color: Colors.grey),
        onTap: onTap,
      ),
    );
  }
}
