import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart'; // 1. Import Firestore
import 'package:firebase_auth/firebase_auth.dart'; // 2. Import Auth
import 'homepage.dart';
import 'cdetail.dart'; // 3. Import Chat Page

class CookDetailsPage extends StatefulWidget {
  final Map<String, String> cookData;

  const CookDetailsPage({super.key, required this.cookData});

  @override
  State<CookDetailsPage> createState() => _CookDetailsPageState();
}

class _CookDetailsPageState extends State<CookDetailsPage> {
  bool _isChatLoading = false;

  // 4. Logic to Start or Resume Chat
  Future<void> _handleChatWithCook() async {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please log in to chat")),
      );
      return;
    }

    setState(() => _isChatLoading = true);

    try {
      // Generate a consistent ID for the Cook (In a real app, pass 'uid' in cookData)
      // Here we use the name as a fallback ID for the prototype
      final cookName = widget.cookData['name'] ?? 'Unknown Cook';
      final cookId = widget.cookData['id'] ??
          'cook_${cookName.replaceAll(" ", "").toLowerCase()}';

      // A. Check if a chat already exists between these two users
      final querySnapshot = await FirebaseFirestore.instance
          .collection('chats')
          .where('users', arrayContains: user.uid)
          .get();

      String? existingChatId;

      // Client-side filtering to find the specific chat with this cook
      for (var doc in querySnapshot.docs) {
        final users = List<String>.from(doc['users']);
        if (users.contains(cookId)) {
          existingChatId = doc.id;
          break;
        }
      }

      // B. If no chat exists, create a new one
      if (existingChatId == null) {
        final newChat =
            await FirebaseFirestore.instance.collection('chats').add({
          'users': [user.uid, cookId],
          'names': {
            user.uid: user.displayName ?? 'Customer',
            cookId: cookName,
          },
          'lastMessage': 'Started a new conversation',
          'timestamp': FieldValue.serverTimestamp(),
        });
        existingChatId = newChat.id;
      }

      // C. Navigate to Chat Page
      if (mounted) {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => ChatDetailPage(
              peerName: cookName,
              chatId: existingChatId!,
            ),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Error starting chat: $e")),
        );
      }
    } finally {
      if (mounted) setState(() => _isChatLoading = false);
    }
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
        title: Text(widget.cookData['name'] ?? 'Cook Details',
            style: const TextStyle(color: Colors.white)),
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
        padding: const EdgeInsets.all(16),
        child: Container(
          decoration: BoxDecoration(
            color: white,
            borderRadius: BorderRadius.circular(15),
            boxShadow: [
              BoxShadow(
                  color: Colors.grey.withValues(alpha: 0.3),
                  blurRadius: 4,
                  offset: const Offset(0, 3))
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ClipRRect(
                borderRadius:
                    const BorderRadius.vertical(top: Radius.circular(15)),
                child: SizedBox(
                  width: double.infinity,
                  height: 220,
                  child: _buildImage(widget.cookData['image']),
                ),
              ),

              Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(widget.cookData['name'] ?? '',
                        style: const TextStyle(
                            fontSize: 24, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        const Icon(Icons.location_on, color: Colors.grey),
                        const SizedBox(width: 4),
                        Text(widget.cookData['location'] ?? '',
                            style: const TextStyle(
                                fontSize: 16, color: Colors.grey)),
                      ],
                    ),
                    const SizedBox(height: 16),
                    const Text("Specialties",
                        style: TextStyle(
                            fontSize: 20, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    const Text(
                      "Home-style meals, biryani, paneer curry, chapathi, and more.",
                      style: TextStyle(fontSize: 16, height: 1.4),
                    ),
                    const SizedBox(height: 16),
                    const Text("About the Cook",
                        style: TextStyle(
                            fontSize: 20, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    const Text(
                      "A passionate home chef bringing authentic flavors from traditional kitchens straight to your plate.",
                      style: TextStyle(fontSize: 16, height: 1.4),
                    ),
                    const SizedBox(height: 24),
                    Center(
                      child: ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                            backgroundColor: mocha,
                            padding: const EdgeInsets.symmetric(
                                vertical: 14, horizontal: 24),
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12))),
                        onPressed: _isChatLoading
                            ? null
                            : _handleChatWithCook, // 5. Connect function
                        icon: _isChatLoading
                            ? const SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(
                                    color: Colors.white, strokeWidth: 2))
                            : const Icon(Icons.chat, color: Colors.white),
                        label: Text(
                            _isChatLoading
                                ? "Starting Chat..."
                                : "Chat with Cook",
                            style: const TextStyle(
                                color: Colors.white, fontSize: 16)),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildImage(String? imagePath) {
    if (imagePath == null || imagePath.isEmpty) {
      return Container(
        color: Colors.grey[300],
        child: const Icon(Icons.person, size: 50, color: Colors.grey),
      );
    }
    if (imagePath.startsWith('http')) {
      return Image.network(
        imagePath,
        fit: BoxFit.cover,
        errorBuilder: (c, e, s) => Container(
          color: Colors.grey[300],
          child: const Icon(Icons.broken_image, size: 50, color: Colors.grey),
        ),
      );
    }
    return Image.asset(
      imagePath,
      fit: BoxFit.cover,
      errorBuilder: (c, o, s) => Container(
        color: Colors.grey[300],
        child: const Icon(Icons.person, size: 50, color: Colors.grey),
      ),
    );
  }
}
