
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_chat_core/flutter_chat_core.dart';
import 'package:flutter_chat_ui/flutter_chat_ui.dart';

import '../services/chat_service.dart';

class ChatScreen extends StatefulWidget {
  final String chatId;
  final String currentUserId;
  final String otherUserName;

  const ChatScreen({
    super.key,
    required this.chatId,
    required this.currentUserId,
    required this.otherUserName,
  });

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  late final InMemoryChatController _chatController;
  late final ChatService _chatService;

  StreamSubscription<QuerySnapshot<Map<String, dynamic>>>?
      _messagesSubscription;

  @override
  void initState() {
    super.initState();

    _chatController = InMemoryChatController();
    _chatService = ChatService();

    _listenToMessages();
  }

  // استقبال الرسائل من Firestore بشكل فوري
  void _listenToMessages() {
    _messagesSubscription = _chatService
        .getMessages(widget.chatId)
        .listen((snapshot) async {
      final messages = snapshot.docs.map((doc) {
        final data = doc.data();

        final timestamp = data['createdAt'] as Timestamp?;

        return TextMessage(
          id: doc.id,
          authorId: data['senderUid'] as String,
          createdAt: timestamp?.toDate().toUtc() ??
              DateTime.now().toUtc(),
          text: data['text'] as String,
        );
      }).toList();

      if (!mounted) return;

      await _chatController.setMessages(messages);
    });
  }

  // إرسال رسالة وحفظها في Firestore
  Future<void> _sendMessage(String text) async {
    try {
      await _chatService.sendMessage(
        bookingId: widget.chatId,
        senderUid: widget.currentUserId,
        text: text,
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('تعذر إرسال الرسالة: $e'),
        ),
      );
    }
  }

  @override
  void dispose() {
    _messagesSubscription?.cancel();
    _chatController.dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.otherUserName),
        backgroundColor: const Color(0xFFFF6B35),
        foregroundColor: Colors.white,
      ),
      body: Chat(
        chatController: _chatController,
        currentUserId: widget.currentUserId,
        onMessageSend: (text) {
          _sendMessage(text);
        },
        resolveUser: (UserID id) async {
          return User(
            id: id,
            name: id == widget.currentUserId
                ? 'أنا'
                : widget.otherUserName,
          );
        },
      ),
    );
  }
}
