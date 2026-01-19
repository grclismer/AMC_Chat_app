import 'package:flutter/material.dart';
import '../models/chat_message.dart';
import '../widgets/message_bubble.dart';
import '../widgets/input_bar.dart';
import 'package:flutter_gemini/flutter_gemini.dart';

class ChatScreen extends StatefulWidget {
  @override
  _ChatScreenState createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final List<ChatMessage> messages = [];
  final ScrollController scrollController = ScrollController();

  void addMessage(String text, bool isUser) {
    setState(() {
      messages.add(ChatMessage(
        text: text,
        isUserMessage: isUser,
        timestamp: DateTime.now(),
      ));
    });
    scrollToBottom();
  }

  void scrollToBottom() {
    if (scrollController.hasClients) {
      scrollController.animateTo(
        scrollController.position.maxScrollExtent,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    }
  }

  // FIXED: Changed 'future' to 'Future'
  Future<void> handleSend(String text) async {
    addMessage(text, true);

    try {
      final response = await Gemini.instance.text(text);

      // FIXED: Safely extracting the text from the Gemini response object
      final botResponse = response?.output ?? 'No Response';
      addMessage(botResponse, false);

    } catch (e) {
      addMessage('Error: ${e.toString()}', false);
    }
  }

  @override
  void dispose() {
    scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Chat UI ✅')),
      body: Column(
        children: [
          Expanded(
            child: messages.isEmpty
                ? const Center(child: Text('Send message to start!'))
                : ListView.builder(
              controller: scrollController,
              reverse: false, // Changed to false for standard chat flow
              itemCount: messages.length,
              itemBuilder: (context, index) {
                return MessageBubble(
                  message: messages[index],
                );
              },
            ),
          ),
          // FIXED: Wrapped handleSend to match the expected callback signature
          InputBar(onSendMessage: (text) => handleSend(text)),
        ],
      ),
    );
  }
}