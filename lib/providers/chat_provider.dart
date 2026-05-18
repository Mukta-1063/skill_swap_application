import 'package:flutter/material.dart';
import 'package:skill_swap_project/models/chat_model.dart';

class ChatProvider with ChangeNotifier {
  final List<ChatModel> _chats = [
    ChatModel(
      id: "ch_1",
      senderName: "Rahat Karim",
      lastMessage: "Hi, ready for tomorrow's Python session?",
      time: "10:30 AM",
      unreadCount: 2,
    ),
    ChatModel(
      id: "ch_2",
      senderName: "Anika Rahman",
      lastMessage: "Thank you for the photography tips!",
      time: "Yesterday",
      unreadCount: 0,
    ),
  ];

  List<ChatModel> get chats => _chats;

  void updateLastMessage(String chatId, String message) {
    final index = _chats.indexWhere((c) => c.id == chatId);
    if (index != -1) {
      final current = _chats[index];
      _chats[index] = ChatModel(
        id: current.id,
        senderName: current.senderName,
        lastMessage: message,
        time: "Just Now",
        unreadCount: 0,
      );
      notifyListeners();
    }
  }
}
