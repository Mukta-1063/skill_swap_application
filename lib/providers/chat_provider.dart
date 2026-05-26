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
    ChatModel(
      id: "ch_3",
      senderName: "Samiul Alim",
      lastMessage: "I will bring the notes tomorrow.",
      time: "1h ago",
      unreadCount: 1,
    ),
  ];

  final Map<String, List<String>> _conversations = {
    'ch_1': [
      "Hi there! I saw you want to learn Python.",
      "Yes! And I can teach you Web Development in exchange.",
      "That sounds perfect! Are you free for a session tomorrow?",
    ],
    'ch_2': [
      "Thank you for the photography tips!",
      "You’re welcome — happy to help.",
    ],
    'ch_3': [
      "Hey, are you free for the Python swap tomorrow?",
      "Yes, I’m available in the afternoon.",
    ],
  };

  List<ChatModel> get chats => _chats;

  ChatModel? getChat(String chatId) {
    if (_chats.isEmpty) return null;
    return _chats.firstWhere(
      (chat) => chat.id == chatId,
      orElse: () => _chats.first,
    );
  }

  List<String> getMessages(String chatId) {
    return _conversations[chatId] ?? [];
  }

  void sendMessage(String chatId, String message) {
    if (message.trim().isEmpty) return;

    final chat = getChat(chatId);
    if (chat == null) return;

    _conversations.putIfAbsent(chatId, () => []).add(message.trim());
    updateLastMessage(chatId, message.trim());
    notifyListeners();
  }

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
