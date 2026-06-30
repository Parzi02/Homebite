import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../services/navigation_service.dart';

// Import all pages needed for navigation
import '../user_profile/profile.dart';
import '../home_and_browse/stories.dart';
import '../support_and_info/support.dart';
import '../support_and_info/about.dart';
import '../user_profile/favorites.dart';
import '../user_profile/manage_payment.dart';
import '../order_management/pooling.dart';
import '../support_and_info/chat.dart';
import '../home_and_browse/review.dart';
import '../auth/login.dart';
import '../home_and_browse/cook_recipes.dart'; // Import CookRecipesPage

class SharedDrawer extends StatelessWidget {
  const SharedDrawer({super.key});

  @override
  Widget build(BuildContext context) {
    const Color coffeeBrown = Color(0xFF6B4F4F);
    const Color beige = Color(0xFFF5E8C7);

    return Drawer(
      backgroundColor: beige,
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          const DrawerHeader(
            decoration: BoxDecoration(color: coffeeBrown),
            child: Text(
              "Home Bites",
              style: TextStyle(color: Colors.white, fontSize: 24),
            ),
          ),
          _drawerItem(context, Icons.home, "Home", 0),
          _drawerItem(context, Icons.menu_book, "Menu", 1),
          _drawerItem(context, Icons.shopping_cart, "Cart", 2),
          _drawerItem(context, Icons.history, "Order History", 3),
          _drawerItem(context, Icons.notifications, "Alerts", 4),
          const Divider(),
          _drawerPageItem(
              context, Icons.person, "Profile", const ProfilePage()),
          _drawerPageItem(
              context, Icons.book, "Cook Stories", const CookStoriesPage()),
          _drawerPageItem(context, Icons.restaurant_menu_outlined,
              "Cook Recipes", const CookRecipesPage()), // Added Cook Recipes
          _drawerPageItem(
              context, Icons.reviews, "Reviews", const RatingReviewPage()),
          _drawerPageItem(context, Icons.group, "Pooling", const PoolingPage()),
          _drawerPageItem(context, Icons.chat, "Chat", const ChatPage()),
          _drawerPageItem(
              context, Icons.favorite, "Favorites", const FavoritesPage()),
          _drawerPageItem(
              context, Icons.payment, "Manage Payment", ManagePaymentsPage()),
          _drawerPageItem(
              context, Icons.help_outline, "Support", const SupportFaqPage()),
          _drawerPageItem(
              context, Icons.info_outline, "About", const LegalAboutPage()),

          const Divider(),
          ListTile(
            leading: const Icon(Icons.logout, color: coffeeBrown),
            title: const Text("Logout"),
            onTap: () async {
              await FirebaseAuth.instance.signOut();
              if (context.mounted) {
                Navigator.pushAndRemoveUntil(
                  context,
                  MaterialPageRoute(builder: (context) => const LoginPage()),
                  (route) => false,
                );
              }
            },
          ),
        ],
      ),
    );
  }

  // Helper for Tab Navigation (Home, Menu, Cart, Orders, Alerts)
  Widget _drawerItem(
      BuildContext context, IconData icon, String title, int tabIndex) {
    const Color coffeeBrown = Color(0xFF6B4F4F);
    return ListTile(
      leading: Icon(icon, color: coffeeBrown),
      title: Text(title),
      onTap: () {
        // 1. Close the drawer
        Navigator.pop(context);

        // 2. If we are NOT on the HomePage (e.g. we are on ProfilePage), pop until we are.
        // We assume HomePage is the root of the app after login.
        Navigator.popUntil(context, (route) => route.isFirst);

        // 3. Set the tab index
        NavigationService.instance.setIndex(tabIndex);
      },
    );
  }

  // Helper for Page Navigation (Profile, Chat, etc.)
  Widget _drawerPageItem(
      BuildContext context, IconData icon, String title, Widget page) {
    const Color coffeeBrown = Color(0xFF6B4F4F);
    return ListTile(
      leading: Icon(icon, color: coffeeBrown),
      title: Text(title),
      onTap: () {
        Navigator.pop(context); // Close drawer
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => page),
        );
      },
    );
  }
}
