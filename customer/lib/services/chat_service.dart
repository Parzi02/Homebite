import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../support_and_info/chat.dart'; // Import ChatScreen

// Helper to start a chat with a specific user (e.g., Cook)
Future<void> startChat(BuildContext context, String otherUid, String otherName) async {
  final currentUser = FirebaseAuth.instance.currentUser;
  if (currentUser == null) {
    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text("Please log in to chat")));
    return;
  }

  // Check if chat already exists
  final query = await FirebaseFirestore.instance
      .collection('chats')
      .where('users', arrayContains: currentUser.uid)
      .get();

  String? chatId;
  for (var doc in query.docs) {
    final users = List<String>.from(doc['users']);
    if (users.contains(otherUid)) {
      chatId = doc.id;
      break;
    }
  }

  if (chatId == null) {
    // Create new chat
    final doc = await FirebaseFirestore.instance.collection('chats').add({
      'users': [currentUser.uid, otherUid],
      'names': {
        currentUser.uid: currentUser.displayName ?? 'Customer',
        otherUid: otherName,
      },
      'lastMessage': 'Started a new conversation',
      'timestamp': FieldValue.serverTimestamp(),
    });
    chatId = doc.id;
  }

  // Navigate to ChatScreen
  if (context.mounted) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ChatScreen(
          chatId: chatId!,
          personName: otherName,
          imgPath: 'assets/images/cook1.jpeg', // Placeholder
        ),
      ),
    );
  }
}
