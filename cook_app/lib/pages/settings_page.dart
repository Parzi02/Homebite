import 'package:flutter/material.dart';
import '../auth/auth_service.dart';
import 'auth/login_page.dart';
import 'settings/account_profile_page.dart';
import 'settings/store_status_page.dart';
import 'settings/earnings_page.dart';
import 'settings/help_support_page.dart';
import 'settings/reviews_page.dart';
import 'menu_management_page.dart'; // Added Menu Management for completeness

// 4. Settings Page
class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  // Define theme colors
  static const mochaColor = Color(0xFF4E342E);
  static const beigeColor = Color(0xFFF5F5DC);
  static const accentColor = Color(0xFF8D6E63);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: beigeColor,
      appBar: AppBar(
        title: const Text(
          'Settings',
          style: TextStyle(color: mochaColor, fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: mochaColor),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _buildSettingsGroup('Store Management', [
            _buildListTile(
              context,
              icon: Icons.store_outlined,
              title: 'Profile & Details',
              page: const AccountProfilePage(),
            ),
            _buildDivider(),
            _buildListTile(
              context,
              icon: Icons.access_time,
              title: 'Store Status & Hours',
              page: const StoreStatusPage(),
            ),
            _buildDivider(),
            _buildListTile(
              context,
              icon: Icons.restaurant_menu_outlined,
              title: 'Menu Items',
              page: const MenuManagementPage(),
            ),
          ]),
          _buildSettingsGroup('Financials & Performance', [
            _buildListTile(
              context,
              icon: Icons.account_balance_wallet_outlined,
              title: 'Earnings & Payouts',
              page: const EarningsPage(),
            ),
            _buildDivider(),
            _buildListTile(
              context,
              icon: Icons.rate_review_outlined,
              title: 'Ratings & Reviews',
              page: const ReviewsPage(),
            ),
          ]),
          _buildSettingsGroup('Account & Support', [
            _buildListTile(
              context,
              icon: Icons.help_outline,
              title: 'Help & Support',
              page: const HelpSupportPage(),
            ),
            _buildDivider(),
            ListTile(
              leading: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.red.withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.logout, color: Colors.red),
              ),
              title: const Text(
                'Logout',
                style: TextStyle(
                  color: Colors.red,
                  fontWeight: FontWeight.bold,
                ),
              ),
              onTap: () {
                AuthService.instance.signOut();
                // AuthGate handles the primary navigation, but pushing LoginPage
                // and clearing the stack is a safe fallback after logout.
                Navigator.of(context).pushAndRemoveUntil(
                  MaterialPageRoute(builder: (context) => const LoginPage()),
                  (route) => false,
                );
              },
            ),
          ]),
        ],
      ),
    );
  }

  Widget _buildDivider() {
    return const Divider(
      height: 1,
      color: SettingsPage.accentColor,
      indent: 16,
      endIndent: 16,
    );
  }

  Widget _buildSettingsGroup(String title, List<Widget> children) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 16, 12, 8),
          child: Text(
            title.toUpperCase(),
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              color: SettingsPage.accentColor, // Lighter brown for headers
              fontSize: 13,
              letterSpacing: 1.2,
            ),
          ),
        ),
        Card(
          elevation: 0,
          color: Colors.white.withOpacity(0.6), // Semi-transparent white
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          margin: const EdgeInsets.only(bottom: 16),
          child: Column(
            children: children,
          ), // Children wrapped directly in Column
        ),
      ],
    );
  }

  Widget _buildListTile(
    BuildContext context, {
    required IconData icon,
    required String title,
    required Widget page,
  }) {
    return ListTile(
      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: SettingsPage.mochaColor.withOpacity(0.1),
          shape: BoxShape.circle,
        ),
        child: Icon(icon, color: SettingsPage.mochaColor),
      ),
      title: Text(
        title,
        style: const TextStyle(
          fontWeight: FontWeight.w600,
          color: SettingsPage.mochaColor,
        ),
      ),
      trailing: Icon(
        Icons.chevron_right,
        color: SettingsPage.mochaColor.withOpacity(0.5),
      ),
      onTap: () =>
          Navigator.push(context, MaterialPageRoute(builder: (_) => page)),
    );
  }
}
