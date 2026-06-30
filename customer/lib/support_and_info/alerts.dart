import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart'; // 1. Import Firestore
import 'package:firebase_auth/firebase_auth.dart'; // 2. Import Auth
import 'package:intl/intl.dart'; // 3. Import Intl for formatting

import '../home_and_browse/homepage.dart';

class NotificationsPage extends StatelessWidget {
  const NotificationsPage({super.key});

  // Helper to format timestamp
  String _formatTime(Timestamp? timestamp) {
    if (timestamp == null) return 'Just now';
    final date = timestamp.toDate();
    final now = DateTime.now();
    final diff = now.difference(date);

    if (diff.inMinutes < 60) {
      return '${diff.inMinutes} min ago';
    } else if (diff.inHours < 24) {
      return '${diff.inHours} hour ago';
    } else {
      return DateFormat('MMM dd').format(date);
    }
  }

  @override
  Widget build(BuildContext context) {
    final Color coffee = const Color(0xFF6F4E37);
    final Color mocha = const Color(0xFFD2B48C);
    final Color beige = const Color(0xFFF5F5DC);
    final user = FirebaseAuth.instance.currentUser;

    return Scaffold(
      backgroundColor: beige,
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(60),
        child: AppBar(
          elevation: 0,
          automaticallyImplyLeading: true,
          flexibleSpace: Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [coffee, mocha],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
          ),
          title: const Text(
            'Notifications',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          centerTitle: true,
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
      ),
      drawer: Drawer(
        backgroundColor: beige,
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            DrawerHeader(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [coffee, mocha],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              child: const Text(
                'Home Bites',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            ListTile(
              leading: Icon(Icons.home, color: coffee),
              title: const Text('Home'),
              onTap: () {
                Navigator.pop(context);
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(builder: (context) => const HomePage()),
                );
              },
            ),
            ListTile(
              leading: Icon(Icons.notifications, color: coffee),
              title: const Text('Notifications'),
              onTap: () {
                Navigator.pop(context);
              },
            ),
            ListTile(
              leading: Icon(Icons.logout, color: coffee),
              title: const Text('Logout'),
              onTap: () async {
                await FirebaseAuth.instance.signOut();
                if (context.mounted) Navigator.pop(context);
              },
            ),
          ],
        ),
      ),
      // 4. StreamBuilder for Real-Time Notifications
      body: user == null
          ? const Center(child: Text("Please log in to see notifications"))
          : StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance
                  .collection('notifications')
                  .limit(50) // Fetch last 50 to avoid reading too many
                  .snapshots(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (snapshot.hasError) {
                  debugPrint("Error loading notifications: ${snapshot.error}");
                  return Center(
                      child: Text('Error: ${snapshot.error}')); // Show error on screen
                }

                // Client-side filtering and sorting
                final allDocs = snapshot.data?.docs ?? [];
                final docs = allDocs.where((doc) {
                  final data = doc.data() as Map<String, dynamic>;
                  return data['userId'] == user.uid;
                }).toList();

                docs.sort((a, b) {
                  final tA = (a.data() as Map<String, dynamic>)['timestamp'] as Timestamp?;
                  final tB = (b.data() as Map<String, dynamic>)['timestamp'] as Timestamp?;
                  if (tA == null) return 1;
                  if (tB == null) return -1;
                  return tB.compareTo(tA); // Newest first
                });

                if (docs.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.notifications_off_outlined,
                            size: 60, color: Colors.grey[400]),
                        const SizedBox(height: 10),
                        Text(
                          "No new notifications",
                          style:
                              TextStyle(color: Colors.grey[600], fontSize: 16),
                        ),
                      ],
                    ),
                  );
                }

                return ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: docs.length,
                  itemBuilder: (context, index) {
                    final data = docs[index].data() as Map<String, dynamic>;

                    // Extract data with fallbacks
                    final type = data['type'] ?? 'System';
                    final message = data['message'] ?? 'New update available.';
                    final time = _formatTime(data['timestamp']);

                    IconData icon;
                    Color color;

                    // Logic for icon based on type
                    switch (type) {
                      case 'Offer':
                        icon = Icons.local_offer;
                        color = Colors.brown.shade400;
                        break;
                      case 'Order':
                        icon = Icons.fastfood;
                        color = Colors.orange.shade700;
                        break;
                      default:
                        icon = Icons.info_outline;
                        color = Colors.blue
                            .shade400; // Changed default color for better visibility
                    }

                    return Dismissible(
                      key: Key(docs[index].id),
                      direction: DismissDirection.endToStart,
                      background: Container(
                        alignment: Alignment.centerRight,
                        padding: const EdgeInsets.only(right: 20),
                        decoration: BoxDecoration(
                          color: Colors.red,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(Icons.delete, color: Colors.white),
                      ),
                      onDismissed: (direction) async {
                        // Delete from Firestore
                        await FirebaseFirestore.instance
                            .collection('notifications')
                            .doc(docs[index].id)
                            .delete();
                        
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: const Text('Notification deleted'),
                              backgroundColor: coffee,
                              duration: const Duration(seconds: 2),
                            ),
                          );
                        }
                      },
                      child: Card(
                        color: Colors.white,
                        elevation: 3,
                        margin: const EdgeInsets.symmetric(vertical: 8),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: ListTile(
                          leading: CircleAvatar(
                            backgroundColor: color.withOpacity(0.15),
                            child: Icon(icon, color: color),
                          ),
                          title: Text(
                            message,
                            style: TextStyle(
                              color: coffee,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          subtitle: Text(
                            time,
                            style: TextStyle(color: Colors.grey.shade600),
                          ),
                          trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                          onTap: () {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text('Marked as read: $type'),
                                duration: const Duration(seconds: 1),
                                backgroundColor: coffee,
                              ),
                            );
                            // Optional: Add logic to mark notification as read in Firestore
                          },
                        ),
                      ),
                    );
                  },
                );
              },
            ),
    );
  }
}
