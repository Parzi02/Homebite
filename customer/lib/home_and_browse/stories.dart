import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart'; // 1. Import Firestore
import 'homepage.dart' as home;
import 'review.dart' as review;

import '../widgets/shared_drawer.dart'; // Import SharedDrawer

class CookStoriesPage extends StatelessWidget {
  const CookStoriesPage({super.key});

  // Helper to handle Network vs Asset images
  Widget _buildImage(String? imagePath) {
    if (imagePath == null || imagePath.isEmpty) {
      return Image.asset('assets/images/cook1.jpeg',
          width: double.infinity, height: 220, fit: BoxFit.cover);
    }
    if (imagePath.startsWith('http')) {
      return Image.network(
        imagePath,
        width: double.infinity,
        height: 220,
        fit: BoxFit.cover,
        errorBuilder: (c, e, s) => Container(
            height: 220,
            color: Colors.grey[300],
            child: const Center(
                child: Icon(Icons.broken_image, size: 50, color: Colors.grey))),
      );
    }
    return Image.asset(imagePath,
        width: double.infinity, height: 220, fit: BoxFit.cover);
  }

  @override
  Widget build(BuildContext context) {
    final Color beige = const Color(0xFFF5E8C7);
    final Color mocha = const Color(0xFF6B4F4F);
    final Color white = Colors.white;

    return Scaffold(
      backgroundColor: beige,
      appBar: AppBar(
        backgroundColor: mocha,
        title: const Text(
          'Cook Stories',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        iconTheme: const IconThemeData(color: Colors.white),
        actions: [
          IconButton(
            icon: const Icon(Icons.reviews),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const review.RatingReviewPage(),
                ),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.home),
            onPressed: () {
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (context) => const home.HomePage()),
              );
            },
          ),
        ],
      ),
      drawer: const SharedDrawer(), // Use SharedDrawer
      // 2. Use StreamBuilder for Live Data
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('cooks')
            .where('about', isNotEqualTo: '') // Only show cooks who have written an 'About' section
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return const Center(child: Text("Error loading stories"));
          }
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          final docs = snapshot.data?.docs ?? [];

          if (docs.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.menu_book, size: 60, color: Colors.grey[400]),
                  const SizedBox(height: 10),
                  Text(
                    "No stories shared yet.",
                    style: TextStyle(color: Colors.grey[600], fontSize: 16),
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

              // Safe access with fallbacks
              final name = data['displayName'] ?? data['businessName'] ?? 'Unknown Cook';
              final story = data['about'] ?? 'No story provided.';
              // Use imageUrl if available, otherwise fallback to placeholder
              final String? imageUrl = data['imageUrl'];
              final image = (imageUrl != null && imageUrl.isNotEmpty)
                  ? imageUrl
                  : 'https://placehold.co/600x400/6B4F4F/FFF?text=${name.replaceAll(' ', '+')}';

              return Container(
                margin: const EdgeInsets.only(bottom: 16),
                decoration: BoxDecoration(
                  color: white,
                  borderRadius: BorderRadius.circular(15),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.grey.withOpacity(0.3),
                      blurRadius: 6,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ClipRRect(
                      borderRadius: const BorderRadius.vertical(
                        top: Radius.circular(15),
                      ),
                      child: _buildImage(image),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            name,
                            style: TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                              color: mocha,
                            ),
                          ),
                          if (data['businessName'] != null && data['businessName'] != name)
                            Text(
                              data['businessName'],
                              style: TextStyle(
                                fontSize: 14,
                                color: Colors.grey[600],
                                fontStyle: FontStyle.italic,
                              ),
                            ),
                          const SizedBox(height: 8),
                          Text(
                            story,
                            style: const TextStyle(fontSize: 16, height: 1.5),
                          ),
                          const SizedBox(height: 16),
                          // Contact Info Section
                          // Contact Info Section
                          Builder(
                            builder: (context) {
                              final String? phone = data['phone']?.toString();
                              final String? email = data['email']?.toString();
                              final bool hasPhone = phone != null && phone.isNotEmpty;
                              final bool hasEmail = email != null && email.isNotEmpty;

                              if (hasPhone || hasEmail) {
                                return Container(
                                  padding: const EdgeInsets.all(12),
                                  decoration: BoxDecoration(
                                    color: beige,
                                    borderRadius: BorderRadius.circular(10),
                                    border: Border.all(color: mocha.withOpacity(0.3)),
                                  ),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        "Contact Cook:",
                                        style: TextStyle(
                                          fontWeight: FontWeight.bold,
                                          color: mocha,
                                        ),
                                      ),
                                      const SizedBox(height: 8),
                                      if (hasPhone)
                                        Row(
                                          children: [
                                            Icon(Icons.phone,
                                                size: 16, color: mocha),
                                            const SizedBox(width: 8),
                                            Text(phone,
                                                style: TextStyle(color: mocha)),
                                          ],
                                        ),
                                      if (hasEmail)
                                        Padding(
                                          padding: const EdgeInsets.only(top: 4),
                                          child: Row(
                                            children: [
                                              Icon(Icons.email,
                                                  size: 16, color: mocha),
                                              const SizedBox(width: 8),
                                              Text(email,
                                                  style: TextStyle(color: mocha)),
                                            ],
                                          ),
                                        ),
                                    ],
                                  ),
                                );
                              }
                              return const SizedBox.shrink();
                            },
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }
}
