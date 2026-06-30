import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../auth/login.dart'; // Ensure this import exists for redirection

import 'manage_payment.dart';
import 'manage_address.dart';
import '../order_management/order_history.dart';
import 'favorites.dart';
import '../home_and_browse/offer.dart';
import '../support_and_info/support.dart';
import '../support_and_info/about.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  final User? currentUser = FirebaseAuth.instance.currentUser;
  int _orderCount = 0;
  int _favCount = 0;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchUserStats();
  }

  Future<void> _fetchUserStats() async {
    if (currentUser == null) return;

    try {
      // 1. Get Count of Orders
      final ordersSnapshot = await FirebaseFirestore.instance
          .collection('orders')
          .where('customerId', isEqualTo: currentUser!.uid)
          .count()
          .get();

      // 2. Get Count of Favorites
      final favSnapshot = await FirebaseFirestore.instance
          .collection('favorites')
          .where('userId', isEqualTo: currentUser!.uid)
          .count()
          .get();

      if (mounted) {
        setState(() {
          _orderCount = ordersSnapshot.count ?? 0;
          _favCount = favSnapshot.count ?? 0;
          _isLoading = false;
        });
      }
    } catch (e) {
      debugPrint("Error fetching stats: $e");
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    const Color mocha = Color(0xFF4B2E05);
    const Color beige = Color(0xFFF5E8C7);

    return Scaffold(
      backgroundColor: beige,
      appBar: AppBar(
        backgroundColor: mocha,
        title: const Text(
          "My Profile",
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        elevation: 3,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // ---------- Header ----------
            Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [Color(0xFF4B2E05), Color(0xFF6F4E37)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              padding: const EdgeInsets.symmetric(vertical: 30),
              child: Column(
                children: [
                  Stack(
                    alignment: Alignment.bottomRight,
                    children: [
                      CircleAvatar(
                        radius: 50,
                        backgroundColor: Colors.white,
                        child: CircleAvatar(
                          radius: 46,
                          // Show Google Photo if available, else asset fallback
                          backgroundImage: currentUser?.photoURL != null
                              ? NetworkImage(currentUser!.photoURL!)
                                  as ImageProvider
                              : const AssetImage('assets/images/profile.jpeg'),
                        ),
                      ),
                      Container(
                        decoration: const BoxDecoration(
                          color: Colors.white,
                          shape: BoxShape.circle,
                        ),
                        child: IconButton(
                          icon: const Icon(Icons.edit, color: mocha, size: 20),
                          onPressed: () {
                            _showEditPhotoDialog(context);
                          },
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(
                    currentUser?.displayName ?? "Guest User",
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    currentUser?.email ?? "No Email Linked",
                    style: const TextStyle(
                      color: Color.fromRGBO(255, 255, 255, 0.9),
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            ),

            // ---------- Quick Info Section ----------
            Container(
              padding: const EdgeInsets.symmetric(vertical: 20),
              color: Colors.white,
              child: _isLoading
                  ? const Center(child: CircularProgressIndicator(color: mocha))
                  : Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        _QuickAction(
                            icon: Icons.favorite,
                            label: "Favorites",
                            value: "$_favCount"),
                        _QuickAction(
                            icon: Icons.history,
                            label: "Orders",
                            value: "$_orderCount"),
                        const _QuickAction(
                            icon: Icons.wallet,
                            label: "Wallet",
                            value: "₹0"), // Placeholder for now
                      ],
                    ),
            ),

            const SizedBox(height: 20),

            // ---------- Account Settings ----------
            _sectionTitle("Account Settings", mocha),
            _menuItem(context, Icons.credit_card, "Manage Payment Methods",
                const ManagePaymentsPage(), mocha),
            _menuItem(context, Icons.location_on, "Manage Addresses",
                const ManageAddressesPage(), mocha),
            _menuItem(context, Icons.history, "Order History / Reorder",
                OrderHistoryPage(), mocha),
            _menuItem(context, Icons.favorite, "Favorites / Bookmarks",
                const FavoritesPage(), mocha),
            _menuItem(context, Icons.local_offer, "Offers / Coupons",
                const OffersPage(), mocha),

            const SizedBox(height: 15),

            // ---------- Help Section ----------
            _sectionTitle("Help & Info", mocha),
            _menuItem(context, Icons.support_agent, "Help / FAQ",
                const SupportFaqPage(), mocha),
            _menuItem(context, Icons.info_outline, "Legal / About",
                const LegalAboutPage(), mocha),

            const SizedBox(height: 25),

            // ---------- Logout ----------
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: mocha,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  minimumSize: const Size(double.infinity, 50),
                ),
                onPressed: () {
                  showDialog(
                    context: context,
                    builder: (context) => AlertDialog(
                      backgroundColor: beige,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      title: const Text("Confirm Logout",
                          style: TextStyle(
                              color: mocha, fontWeight: FontWeight.bold)),
                      content: const Text(
                        "Are you sure you want to logout?",
                        style: TextStyle(color: mocha),
                      ),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(context),
                          child: const Text("Cancel",
                              style: TextStyle(color: mocha)),
                        ),
                        ElevatedButton(
                          style:
                              ElevatedButton.styleFrom(backgroundColor: mocha),
                          onPressed: () async {
                            // 3. Real Logout Logic
                            await FirebaseAuth.instance.signOut();
                            if (context.mounted) {
                              Navigator.pushAndRemoveUntil(
                                  context,
                                  MaterialPageRoute(
                                      builder: (context) => const LoginPage()),
                                  (route) => false);
                            }
                          },
                          child: const Text("Logout",
                              style: TextStyle(color: Colors.white)),
                        ),
                      ],
                    ),
                  );
                },
                icon: const Icon(Icons.logout, color: Colors.white),
                label: const Text(
                  "Logout",
                  style: TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.bold),
                ),
              ),
            ),

            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }

  // --- Edit Photo Dialog ---
  void _showEditPhotoDialog(BuildContext context) {
    final TextEditingController urlController =
        TextEditingController(text: currentUser?.photoURL);

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Update Profile Picture'),
          content: TextField(
            controller: urlController,
            decoration: const InputDecoration(
              labelText: 'Image URL',
              hintText: 'https://example.com/photo.jpg',
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () async {
                try {
                  await currentUser?.updatePhotoURL(urlController.text.trim());
                  await currentUser?.reload();
                  if (mounted) {
                    setState(() {
                      // Trigger rebuild to show new image
                    });
                    Navigator.pop(context);
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Profile picture updated!')),
                    );
                  }
                } catch (e) {
                  debugPrint("Error updating photo: $e");
                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Failed to update: $e')),
                    );
                  }
                }
              },
              child: const Text('Save'),
            ),
          ],
        );
      },
    );
  }

  // --- Section Title Widget ---
  static Widget _sectionTitle(String title, Color mocha) {
    return Padding(
      padding: const EdgeInsets.only(left: 20, bottom: 6),
      child: Align(
        alignment: Alignment.centerLeft,
        child: Text(
          title,
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: mocha,
          ),
        ),
      ),
    );
  }

  // --- Menu Tile Widget ---
  static Widget _menuItem(BuildContext context, IconData icon, String title,
      Widget page, Color mocha) {
    return Card(
      color: Colors.white,
      elevation: 2,
      margin: const EdgeInsets.symmetric(vertical: 5, horizontal: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ListTile(
        leading: Icon(icon, color: mocha),
        title: Text(title, style: TextStyle(color: mocha)),
        trailing: Icon(Icons.arrow_forward_ios, size: 16, color: mocha),
        onTap: () {
          Navigator.push(context, MaterialPageRoute(builder: (_) => page));
        },
      ),
    );
  }
}

// --- Quick Action Small Widget ---
class _QuickAction extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  const _QuickAction(
      {required this.icon, required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    const Color mocha = Color(0xFF4B2E05);
    return Column(
      children: [
        Icon(icon, size: 28, color: mocha),
        const SizedBox(height: 5),
        Text(value,
            style: const TextStyle(
                fontWeight: FontWeight.bold, fontSize: 16, color: mocha)),
        Text(label,
            style: const TextStyle(fontSize: 13, color: Color(0xFF4B2E05))),
      ],
    );
  }
}
