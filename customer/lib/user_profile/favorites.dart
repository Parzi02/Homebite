import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart'; // 1. Import Firestore
import 'package:firebase_auth/firebase_auth.dart'; // 2. Import Auth

class FavoritesPage extends StatefulWidget {
  const FavoritesPage({super.key});

  @override
  State<FavoritesPage> createState() => _FavoritesPageState();
}

class _FavoritesPageState extends State<FavoritesPage> {
  final Color mocha = const Color(0xFF6B4F4F);
  final Color beige = const Color(0xFFF5E8C7);
  final User? currentUser = FirebaseAuth.instance.currentUser;

  // Helper to remove favorite from Firebase
  Future<void> _removeFavorite(String docId) async {
    try {
      await FirebaseFirestore.instance
          .collection('favorites')
          .doc(docId)
          .delete();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Removed from favorites')),
        );
      }
    } catch (e) {
      debugPrint("Error removing favorite: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: beige,
      appBar: AppBar(
        backgroundColor: mocha,
        title: const Text('Favorites & Bookmarks',
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: currentUser == null
          ? const Center(child: Text("Please log in to view favorites"))
          : StreamBuilder<QuerySnapshot>(
              // 3. Listen to 'favorites' collection for current user
              stream: FirebaseFirestore.instance
                  .collection('favorites')
                  .where('userId', isEqualTo: currentUser!.uid)
                  .snapshots(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (snapshot.hasError) {
                  return const Center(child: Text("Error loading favorites"));
                }

                final docs = snapshot.data?.docs ?? [];

                if (docs.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.favorite_border,
                            size: 60, color: Colors.grey[400]),
                        const SizedBox(height: 10),
                        Text(
                          'No favorites yet!',
                          style:
                              TextStyle(fontSize: 16, color: Colors.grey[600]),
                        ),
                      ],
                    ),
                  );
                }

                // Separate items by type (dish vs chef)
                final favDishes =
                    docs.where((d) => d['type'] == 'dish').toList();
                final favChefs = docs
                    .where((d) => d['type'] == 'chef' || d['type'] == 'cook')
                    .toList();

                return SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // --- Favorite Dishes Section ---
                      if (favDishes.isNotEmpty) ...[
                        Text(
                          "Favorite Dishes",
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                            color: mocha,
                          ),
                        ),
                        const SizedBox(height: 12),
                        ...favDishes.map((doc) {
                          final data = doc.data() as Map<String, dynamic>;
                          return Card(
                            elevation: 3,
                            margin: const EdgeInsets.only(bottom: 12),
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12)),
                            child: ListTile(
                              leading: const Icon(Icons.fastfood,
                                  color: Color(0xFF6B4F4F)),
                              title: Text(
                                data['name'] ?? 'Unknown Dish',
                                style: const TextStyle(
                                    fontWeight: FontWeight.bold, fontSize: 16),
                              ),
                              subtitle: data['price'] != null
                                  ? Text("₹${data['price']}")
                                  : null,
                              trailing: IconButton(
                                icon:
                                    const Icon(Icons.delete, color: Colors.red),
                                onPressed: () => _removeFavorite(doc.id),
                              ),
                            ),
                          );
                        }),
                        const SizedBox(height: 30),
                      ],

                      // --- Favorite Chefs Section ---
                      if (favChefs.isNotEmpty) ...[
                        Text(
                          "Bookmarked Chefs",
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                            color: mocha,
                          ),
                        ),
                        const SizedBox(height: 12),
                        ...favChefs.map((doc) {
                          final data = doc.data() as Map<String, dynamic>;
                          return Card(
                            elevation: 3,
                            margin: const EdgeInsets.only(bottom: 12),
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12)),
                            child: ListTile(
                              leading: const Icon(Icons.person,
                                  color: Color(0xFF6B4F4F)),
                              title: Text(
                                data['name'] ?? 'Unknown Chef',
                                style: const TextStyle(
                                    fontWeight: FontWeight.bold, fontSize: 16),
                              ),
                              trailing: IconButton(
                                icon:
                                    const Icon(Icons.delete, color: Colors.red),
                                onPressed: () => _removeFavorite(doc.id),
                              ),
                            ),
                          );
                        }),
                      ],
                    ],
                  ),
                );
              },
            ),
    );
  }
}
