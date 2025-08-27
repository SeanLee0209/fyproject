import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'counselling_request_service.dart';

class ChatbotPage extends StatefulWidget {
  const ChatbotPage({super.key});

  @override
  State<ChatbotPage> createState() => _ChatbotPageState();
}

class _ChatbotPageState extends State<ChatbotPage> {
  final List<Map<String, dynamic>> _messages = [];
  final TextEditingController _controller = TextEditingController();
  final ImagePicker _picker = ImagePicker();
  bool _isEscalated = false;

  // ✅ Escalate to Admin
  void _escalateToCounselor() {
    if (_isEscalated) return;

    CounsellingRequestService().addRequest("user123", "Need urgent counselling");

    setState(() {
      _isEscalated = true;
      _messages.add({
        "type": "text",
        "message": "✅ Already escalate to admin. Please wait for the admin to response.",
        "isUser": false,
      });
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Escalation request sent to admin.")),
    );
  }

  // ✅ Send text message
  void _sendMessage() {
    if (_controller.text.trim().isEmpty) return;
    setState(() {
      _messages.add({
        "type": "text",
        "message": _controller.text.trim(),
        "isUser": true,
      });
    });

    _controller.clear();

    // Fake bot reply
    Future.delayed(const Duration(milliseconds: 500), () {
      setState(() {
        _messages.add({
          "type": "text",
          "message": "🤖 I'm Robo, How can I help you?",
          "isUser": false,
        });
      });
    });
  }

  // ✅ Pick image
  Future<void> _pickImage() async {
    final XFile? pickedFile =
        await _picker.pickImage(source: ImageSource.gallery);
    if (pickedFile != null) {
      setState(() {
        _messages.add({
          "type": "image",
          "message": File(pickedFile.path),
          "isUser": true,
        });
      });

      // Fake bot reply
      Future.delayed(const Duration(milliseconds: 600), () {
        setState(() {
          _messages.add({
            "type": "text",
            "message": "📷 Image received! Processing your photo...",
            "isUser": false,
          });
        });
      });
    }
  }

  // ✅ Build chat bubble
  Widget _buildMessage(Map<String, dynamic> msg) {
    final bool isUser = msg["isUser"] ?? false;

    if (msg["type"] == "text") {
      return Align(
        alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
        child: Container(
          margin: const EdgeInsets.symmetric(vertical: 4),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: isUser ? Colors.blue[200] : Colors.grey[300],
            borderRadius: BorderRadius.circular(12),
          ),
          child: Text(msg["message"]),
        ),
      );
    } else if (msg["type"] == "image") {
      return Align(
        alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
        child: Container(
          margin: const EdgeInsets.symmetric(vertical: 4),
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: isUser ? Colors.blue[100] : Colors.grey[300],
            borderRadius: BorderRadius.circular(12),
          ),
          child: Image.file(
            msg["message"] as File,
            height: 150,
          ),
        ),
      );
    }
    return const SizedBox.shrink();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Chatbot"),
        actions: [
          // ✅ Escalate Button on AppBar
          IconButton(
            icon: const Icon(Icons.support_agent),
            tooltip: "Escalate to Admin",
            onPressed: _isEscalated ? null : _escalateToCounselor,
          ),
        ],
      ),
      body: Column(
        children: [
          // ✅ Chat Messages
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(10),
              itemCount: _messages.length,
              itemBuilder: (context, index) {
                return _buildMessage(_messages[index]);
              },
            ),
          ),

          // ✅ Input Bar
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
            color: Colors.grey[200],
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _controller,
                    decoration: const InputDecoration(
                      hintText: "Ask anything",
                      border: InputBorder.none,
                    ),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.image),
                  onPressed: _pickImage,
                ),
                IconButton(
                  icon: const Icon(Icons.send),
                  onPressed: _sendMessage,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
