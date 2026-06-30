import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

// Import your other pages for the Drawer
import '../home_and_browse/homepage.dart';

import '../widgets/shared_drawer.dart'; // Import SharedDrawer
import '../services/chat_service.dart'; // Import ChatService

class ChatPage extends StatefulWidget {
  const ChatPage({super.key});

  @override
  State<ChatPage> createState() => _ChatPageState();
}

class _ChatPageState extends State<ChatPage> {
  final User? currentUser = FirebaseAuth.instance.currentUser;

  void _showCookSelectionDialog(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        decoration: const BoxDecoration(
          color: Color(0xFFF5E8C7),
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              "Start a New Chat",
              style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF4B2E05)),
            ),
            const SizedBox(height: 10),
            Expanded(
              child: StreamBuilder<QuerySnapshot>(
                stream: FirebaseFirestore.instance
                    .collection('cooks')
                    .where('isOnline', isEqualTo: true)
                    .snapshots(),
                builder: (context, snapshot) {
                  if (!snapshot.hasData) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  final cooks = snapshot.data!.docs;
                  if (cooks.isEmpty) {
                    return const Center(child: Text("No cooks online."));
                  }
                  return ListView.builder(
                    itemCount: cooks.length,
                    itemBuilder: (context, index) {
                      final data = cooks[index].data() as Map<String, dynamic>;
                      final name = data['businessName'] ??
                          data['displayName'] ??
                          'Unknown Cook';
                      return ListTile(
                        leading: CircleAvatar(
                          backgroundColor: const Color(0xFF4B2E05),
                          child: Text(name[0].toUpperCase(),
                              style: const TextStyle(color: Colors.white)),
                        ),
                        title: Text(name,
                            style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF4B2E05))),
                        onTap: () {
                          Navigator.pop(context); // Close sheet
                          startChat(context, cooks[index].id, name);
                        },
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    const Color coffeeBrown = Color(0xFF4B2E05);
    const Color beige = Color(0xFFF5E8C7);

    if (currentUser == null) {
      return const Scaffold(body: Center(child: Text("Please log in to chat")));
    }

    return Scaffold(
      backgroundColor: beige,
      appBar: AppBar(
        backgroundColor: coffeeBrown,
        title: const Text(
          "Messages",
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.add_comment, color: Colors.white),
            onPressed: () {
              _showCookSelectionDialog(context);
            },
            tooltip: "Start New Chat",
          ),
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
      drawer: const SharedDrawer(), // Use SharedDrawer
      body: Stack(
        children: [
          Image.asset(
            'assets/bg/bg1.jpeg',
            fit: BoxFit.cover,
            width: double.infinity,
            height: double.infinity,
          ),
          Container(color: beige.withValues(alpha: 0.5)),

          // Real-time Chat List
          StreamBuilder<QuerySnapshot>(
            stream: FirebaseFirestore.instance
                .collection('chats')
                .where('users', arrayContains: currentUser!.uid)
                .snapshots(),
            builder: (context, snapshot) {
              if (snapshot.hasError) {
                return Center(child: Text("Error: ${snapshot.error}"));
              }
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }

              final docs = snapshot.data?.docs ?? [];
              // Sort client-side to avoid index requirement
              docs.sort((a, b) {
                final tA = a['timestamp'] as Timestamp?;
                final tB = b['timestamp'] as Timestamp?;
                if (tA == null) return -1;
                if (tB == null) return 1;
                return tB.compareTo(tA); // Descending
              });

              if (docs.isEmpty) {
                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.chat_bubble_outline,
                          size: 60, color: coffeeBrown),
                      const SizedBox(height: 10),
                      const Text(
                        "No active conversations",
                        style: TextStyle(color: coffeeBrown, fontSize: 18),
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
                  final chatId = docs[index].id;

                  // Determine the "Other" person's name
                  final namesMap = data['names'] as Map<String, dynamic>? ?? {};
                  String otherName = 'Unknown';
                  String imgPath =
                      'assets/images/cook1.jpeg'; // Default placeholder

                  namesMap.forEach((uid, name) {
                    if (uid != currentUser!.uid) {
                      otherName = name;
                      // Logic to pick image based on name or ID could go here
                    }
                  });

                  return _chatTile(
                    context,
                    chatId,
                    otherName,
                    data['lastMessage'] ?? '',
                    imgPath,
                  );
                },
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _chatTile(BuildContext context, String chatId, String name,
      String message, String imgPath) {
    const Color coffeeBrown = Color(0xFF4B2E05);
    return Dismissible(
      key: Key(chatId),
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
      confirmDismiss: (direction) async {
        // Show confirmation dialog
        return await showDialog<bool>(
              context: context,
              builder: (context) => AlertDialog(
                title: const Text('Delete Chat'),
                content: Text(
                    'Are you sure you want to delete this conversation with $name?'),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.of(context).pop(false),
                    child: const Text('Cancel'),
                  ),
                  TextButton(
                    onPressed: () => Navigator.of(context).pop(true),
                    style: TextButton.styleFrom(foregroundColor: Colors.red),
                    child: const Text('Delete'),
                  ),
                ],
              ),
            ) ??
            false;
      },
      onDismissed: (direction) async {
        // Delete chat and all its messages
        await FirebaseFirestore.instance
            .collection('chats')
            .doc(chatId)
            .delete();

        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Chat deleted'),
              backgroundColor: coffeeBrown,
              duration: Duration(seconds: 2),
            ),
          );
        }
      },
      child: Card(
        elevation: 3,
        margin: const EdgeInsets.symmetric(vertical: 8),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        child: ListTile(
          leading: CircleAvatar(
            backgroundImage: AssetImage(imgPath),
            radius: 28,
            backgroundColor: Colors.grey[300], // Fallback if image missing
          ),
          title: Text(
            name,
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              color: coffeeBrown,
            ),
          ),
          subtitle: Text(
            message,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(color: Colors.black54),
          ),
          trailing: const Icon(Icons.chevron_right, color: coffeeBrown),
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => ChatScreen(
                  chatId: chatId,
                  personName: name,
                  imgPath: imgPath,
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

// --- Chat Screen (Individual Conversation) ---

class ChatScreen extends StatefulWidget {
  final String chatId; // Added to identify the specific chat
  final String personName;
  final String imgPath;

  const ChatScreen(
      {super.key,
      required this.chatId,
      required this.personName,
      required this.imgPath});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final TextEditingController _controller = TextEditingController();
  final User? currentUser = FirebaseAuth.instance.currentUser;

  Future<void> _sendMessage() async {
    if (_controller.text.trim().isEmpty || currentUser == null) return;

    final text = _controller.text.trim();
    _controller.clear();

    // 1. Add message to subcollection
    await FirebaseFirestore.instance
        .collection('chats')
        .doc(widget.chatId)
        .collection('messages')
        .add({
      'text': text,
      'senderId': currentUser!.uid,
      'timestamp': FieldValue.serverTimestamp(),
    });

    // 2. Update the parent chat document with the last message
    await FirebaseFirestore.instance
        .collection('chats')
        .doc(widget.chatId)
        .update({
      'lastMessage': text,
      'timestamp': FieldValue.serverTimestamp(),
    });
  }

  @override
  Widget build(BuildContext context) {
    const Color coffeeBrown = Color(0xFF4B2E05);
    const Color beige = Color(0xFFF5E8C7);

    return Scaffold(
      appBar: AppBar(
        backgroundColor: coffeeBrown,
        title: Row(
          children: [
            CircleAvatar(
              backgroundImage: AssetImage(widget.imgPath),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                widget.personName,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
      body: Container(
        color: beige.withValues(alpha: 0.4),
        child: Column(
          children: [
            Expanded(
              child: StreamBuilder<QuerySnapshot>(
                stream: FirebaseFirestore.instance
                    .collection('chats')
                    .doc(widget.chatId)
                    .collection('messages')
                    .orderBy('timestamp', descending: false) // Oldest first
                    .snapshots(),
                builder: (context, snapshot) {
                  if (!snapshot.hasData) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  final messages = snapshot.data!.docs;

                  return ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: messages.length,
                    itemBuilder: (context, index) {
                      final msgData =
                          messages[index].data() as Map<String, dynamic>;
                      final isMe = msgData['senderId'] == currentUser?.uid;

                      return Align(
                        alignment:
                            isMe ? Alignment.centerRight : Alignment.centerLeft,
                        child: Container(
                          margin: const EdgeInsets.symmetric(vertical: 6),
                          padding: const EdgeInsets.all(12),
                          constraints: BoxConstraints(
                              maxWidth:
                                  MediaQuery.of(context).size.width * 0.75),
                          decoration: BoxDecoration(
                              color: isMe
                                  ? coffeeBrown.withValues(alpha: 0.9)
                                  : Colors.white,
                              borderRadius: BorderRadius.only(
                                topLeft: const Radius.circular(12),
                                topRight: const Radius.circular(12),
                                bottomLeft: isMe
                                    ? const Radius.circular(12)
                                    : Radius.zero,
                                bottomRight: isMe
                                    ? Radius.zero
                                    : const Radius.circular(12),
                              ),
                              boxShadow: [
                                BoxShadow(
                                    color: Colors.black.withOpacity(0.05),
                                    offset: const Offset(0, 2),
                                    blurRadius: 4)
                              ]),
                          child: Text(
                            msgData['text'] ?? '',
                            style: TextStyle(
                                color: isMe ? Colors.white : coffeeBrown,
                                fontSize: 16),
                          ),
                        ),
                      );
                    },
                  );
                },
              ),
            ),
            Container(
              color: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _controller,
                      decoration: const InputDecoration(
                        hintText: "Type a message...",
                        border: InputBorder.none,
                      ),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.send, color: coffeeBrown),
                    onPressed: _sendMessage,
                  )
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
