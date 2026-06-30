import 'package:flutter/material.dart';
import 'chat.dart';

/// Thin wrapper that forwards to the canonical ChatScreen widget defined in
/// `chat.dart`. This file intentionally keeps the `import 'chat.dart';`
/// and uses it so the import is not reported as unused by the analyzer.
class ChatConversationPage extends StatelessWidget {
  final String
      chatId; // 1. Added: Required to identify the conversation in Firebase
  final String personName;
  final String imgPath;

  const ChatConversationPage(
      {super.key,
      required this.chatId, // 2. Added to constructor
      required this.personName,
      required this.imgPath});

  @override
  Widget build(BuildContext context) {
    // Forward to the ChatScreen widget implemented in chat.dart
    return ChatScreen(
        chatId: chatId, // 3. Pass the ID forward
        personName: personName,
        imgPath: imgPath);
  }
}
