import 'package:flutter/material.dart';

// 4c. Help & Support Page
class HelpSupportPage extends StatelessWidget {
  const HelpSupportPage({super.key});

  @override
  Widget build(BuildContext context) {
    // Define theme colors
    const mochaColor = Color(0xFF4E342E);
    const beigeColor = Color(0xFFF5F5DC);
    const accentColor = Color(0xFF8D6E63);

    return Scaffold(
      backgroundColor: beigeColor, // Beige background
      appBar: AppBar(
        title: const Text(
          'Help & Support',
          style: TextStyle(color: mochaColor, fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: mochaColor),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Contact Support Button
          ElevatedButton.icon(
            onPressed: () {
              // Placeholder action for Contact Support
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text(
                    'Support chat is coming soon! Please check our FAQ below.',
                  ),
                  backgroundColor: mochaColor,
                ),
              );
            },
            icon: const Icon(Icons.support_agent_rounded), // Updated icon
            label: const Text(
              'Contact Support Chat',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: mochaColor,
              foregroundColor: beigeColor,
              padding: const EdgeInsets.symmetric(vertical: 20),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              elevation: 4,
            ),
          ),
          const SizedBox(height: 32),

          // FAQ Header
          const Text(
            'Frequently Asked Questions',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: mochaColor,
            ),
          ),
          const SizedBox(height: 16),

          // FAQ Items
          Card(
            color: Colors.white.withOpacity(0.6),
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            child: Theme(
              // Remove default divider lines for a cleaner look
              data: Theme.of(
                context,
              ).copyWith(dividerColor: Colors.transparent),
              child: Column(
                children: [
                  const ExpansionTile(
                    leading: Icon(Icons.restaurant_menu, color: accentColor),
                    title: Text(
                      'How do I update my menu?',
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        color: mochaColor,
                      ),
                    ),
                    iconColor: mochaColor,
                    collapsedIconColor: mochaColor,
                    children: [
                      Padding(
                        padding: EdgeInsets.fromLTRB(16, 0, 16, 16),
                        child: Text(
                          'Navigate to the "Menu" tab from the main dashboard. Here you can toggle item availability or tap on an item to edit its details.',
                          style: TextStyle(
                            color: Color(0xFF5D4037),
                            height: 1.4,
                          ),
                        ),
                      ),
                    ],
                  ),
                  Divider(height: 1, color: accentColor.withOpacity(0.3)),
                  const ExpansionTile(
                    leading: Icon(
                      Icons.pause_circle_outline,
                      color: accentColor,
                    ),
                    title: Text(
                      'How do I pause new orders?',
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        color: mochaColor,
                      ),
                    ),
                    iconColor: mochaColor,
                    collapsedIconColor: mochaColor,
                    children: [
                      Padding(
                        padding: EdgeInsets.fromLTRB(16, 0, 16, 16),
                        child: Text(
                          'On the main "Dashboard" screen, use the "Accepting Orders" toggle at the top right of the screen to temporarily stop receiving new orders.',
                          style: TextStyle(
                            color: Color(0xFF5D4037),
                            height: 1.4,
                          ),
                        ),
                      ),
                    ],
                  ),
                  Divider(height: 1, color: accentColor.withOpacity(0.3)),
                  const ExpansionTile(
                    leading: Icon(Icons.payments_outlined, color: accentColor),
                    title: Text(
                      'When do I get paid?',
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        color: mochaColor,
                      ),
                    ),
                    iconColor: mochaColor,
                    collapsedIconColor: mochaColor,
                    children: [
                      Padding(
                        padding: EdgeInsets.fromLTRB(16, 0, 16, 16),
                        child: Text(
                          'Payouts are processed weekly every Friday. You can view your earnings and payout history in the "Earnings & Payouts" section under Settings.',
                          style: TextStyle(
                            color: Color(0xFF5D4037),
                            height: 1.4,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
