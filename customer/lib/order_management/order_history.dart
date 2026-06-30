import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart'; // 1. Import Firestore
import 'package:firebase_auth/firebase_auth.dart'; // 2. Import Auth
import 'package:intl/intl.dart'; // 3. Import Intl for Date Format

import '../home_and_browse/homepage.dart';
import '../user_profile/profile.dart';
import '../home_and_browse/stories.dart';
import '../support_and_info/support.dart';
import '../support_and_info/about.dart';
import '../home_and_browse/menu.dart';
import '../user_profile/favorites.dart';
import '../user_profile/manage_payment.dart';
import '../support_and_info/alerts.dart';
import '../home_and_browse/review.dart';
import 'pooling.dart';

class OrderHistoryPage extends StatelessWidget {
  final Color mocha = const Color(0xFF4B2E05);
  final Color beige = const Color(0xFFF5E8C7);

  const OrderHistoryPage({super.key});

  // Helper to format Firestore Timestamp to String
  String _formatDate(Timestamp? timestamp) {
    if (timestamp == null) return 'Unknown Date';
    final date = timestamp.toDate();
    return DateFormat('MMM dd, yyyy • hh:mm a').format(date);
  }

  // Helper to handle missing images
  Widget _buildOrderImage(List<dynamic>? items) {
    // Try to get the image of the first item, or fallback
    // Note: In a real app, you might store a specific 'orderImage' or use the first item's image URL
    // For now, we use a generic asset since 'items' is a list of maps which might not have image URLs directly stored in the order doc
    return Image.asset(
      'assets/images/dish1.jpeg', // Generic fallback
      height: 60,
      width: 60,
      fit: BoxFit.cover,
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    return Scaffold(
      backgroundColor: beige,
      appBar: AppBar(
        backgroundColor: mocha,
        title: const Text(
          "Order History",
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.home, color: Colors.white),
            onPressed: () {
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (context) => const HomePage()),
              );
            },
          ),
        ],
      ),
      drawer: _buildDrawer(context),
      body: Stack(
        children: [
          Image.asset(
            'assets/bg/bg1.jpeg',
            fit: BoxFit.cover,
            width: double.infinity,
            height: double.infinity,
          ),
          Container(color: beige.withOpacity(0.4)),

          // 4. Live Data Stream
          user == null
              ? const Center(child: Text("Please log in to view history"))
              : StreamBuilder<QuerySnapshot>(
                  // Listen to orders for this specific customer
                  stream: FirebaseFirestore.instance
                      .collection('orders')
                      .where('customerId', isEqualTo: user.uid)
                      .snapshots(),
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const Center(child: CircularProgressIndicator());
                    }

                    if (snapshot.hasError) {
                      return const Center(child: Text("Error loading orders"));
                    }

                    final docs = snapshot.data?.docs ?? [];

                    if (docs.isEmpty) {
                      return Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.receipt_long,
                                size: 64, color: Colors.grey[400]),
                            const SizedBox(height: 16),
                            Text(
                              "No orders yet",
                              style: TextStyle(
                                  fontSize: 18, color: Colors.grey[600]),
                            ),
                          ],
                        ),
                      );
                    }

                    // Sort client-side to avoid needing a composite index immediately
                    docs.sort((a, b) {
                      final tA = a['orderTime'] as Timestamp?;
                      final tB = b['orderTime'] as Timestamp?;
                      if (tA == null || tB == null) return 0;
                      return tB.compareTo(tA); // Newest first
                    });

                    return Padding(
                      padding: const EdgeInsets.all(16),
                      child: ListView.builder(
                        itemCount: docs.length,
                        itemBuilder: (context, index) {
                          final data =
                              docs[index].data() as Map<String, dynamic>;
                          return _buildOrderCard(data);
                        },
                      ),
                    );
                  },
                ),
        ],
      ),
    );
  }

  // --- Drawer ---
  Drawer _buildDrawer(BuildContext context) {
    return Drawer(
      backgroundColor: beige,
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          DrawerHeader(
            decoration: BoxDecoration(color: mocha),
            child: const Text("Home Bites",
                style: TextStyle(color: Colors.white, fontSize: 24)),
          ),
          _drawerItem(Icons.person, "Profile", const ProfilePage(), context),
          _drawerItem(
              Icons.book, "Cook Stories", const CookStoriesPage(), context),
          _drawerItem(
              Icons.reviews, "Reviews", const RatingReviewPage(), context),
          _drawerItem(
              Icons.support_agent, "Support", const SupportFaqPage(), context),
          _drawerItem(
              Icons.info_outline, "About", const LegalAboutPage(), context),
          _drawerItem(Icons.menu_book, "Menu", const MenuPage(), context),
          _drawerItem(
              Icons.favorite, "Favorites", const FavoritesPage(), context),
          _drawerItem(Icons.group, "Pooling", const PoolingPage(), context),
          _drawerItem(
              Icons.payment, "Manage Payment", ManagePaymentsPage(), context),
          _drawerItem(
              Icons.notifications, "Alerts", NotificationsPage(), context),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.logout),
            title: const Text("Logout"),
            onTap: () async {
              await FirebaseAuth.instance.signOut();
              if (context.mounted) {
                Navigator.pop(context); // close drawer
                // Navigate to login if needed
              }
            },
          ),
        ],
      ),
    );
  }

  static ListTile _drawerItem(
      IconData icon, String title, Widget page, BuildContext context) {
    return ListTile(
      leading: Icon(icon, color: const Color(0xFF4B2E05)),
      title: Text(title, style: const TextStyle(color: Color(0xFF4B2E05))),
      onTap: () {
        Navigator.pop(context); // close drawer before navigating
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => page),
        );
      },
    );
  }

  // --- Order Card ---
  Widget _buildOrderCard(Map<String, dynamic> order) {
    Color statusColor;
    String status = order['status'] ?? 'Pending';

    switch (status.toLowerCase()) {
      case 'delivered':
        statusColor = Colors.green; // Completed -> Green
        break;
      case 'cancelled':
        statusColor = Colors.redAccent;
        break;
      case 'ready':
        statusColor = Colors.purple;
        break;
      case 'preparing':
      case 'cooking':
        statusColor = Colors.blue;
        break;
      case 'pending':
        statusColor = Colors.red; // Start -> Red
        break;
      default:
        statusColor = Colors.orange;
    }

    // Construct a summary of items (e.g., "2x Burger, 1x Fries")
    List<dynamic> items = order['items'] ?? [];
    
    // Fix for "nullx": Check both 'quantity' and 'qty'
    String itemsSummary = items.map((i) {
      final qty = i['quantity'] ?? i['qty'] ?? 1;
      return "${qty}x ${i['name']}";
    }).join(", ");
    
    if (itemsSummary.isEmpty) itemsSummary = "Assorted Items";

    // Get Cook Name (Title)
    // We take the cook name from the first item, as orders are split by cook.
    String cookName = "Home Kitchen";
    if (items.isNotEmpty && items[0]['cookName'] != null) {
      cookName = items[0]['cookName'];
    }

    return Card(
      color: Colors.white.withOpacity(0.9),
      margin: const EdgeInsets.symmetric(vertical: 10),
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: ListTile(
        contentPadding: const EdgeInsets.all(16),
        leading: ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: _buildOrderImage(items),
        ),
        title: Text(cookName, // Show Cook Name as Title
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
                color: mocha, fontWeight: FontWeight.bold, fontSize: 16)),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 4),
            Text(itemsSummary, // Show Items as Subtitle
                style: TextStyle(color: Colors.grey[700], fontSize: 14, fontWeight: FontWeight.w500)),
            const SizedBox(height: 4),
            Text(_formatDate(order['orderTime']),
                style: TextStyle(color: mocha, fontSize: 12)),
            const SizedBox(height: 4),
            Text("Total: ₹${(order['total'] ?? 0).toStringAsFixed(2)}",
                style: TextStyle(color: mocha, fontWeight: FontWeight.w500)),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                  color: statusColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: statusColor.withOpacity(0.5))),
              child: Text(
                status.toUpperCase(),
                style: TextStyle(
                    color: statusColor,
                    fontWeight: FontWeight.bold,
                    fontSize: 12),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
