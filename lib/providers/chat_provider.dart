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

  final Map<String, List<Map<String, dynamic>>> _conversations = {
    'ch_1': [
      {'text': 'Hi there! I saw you want to learn Python.', 'isMe': false},
      {
        'text': 'Yes! And I can teach you Web Development in exchange.',
        'isMe': true,
      },
      {
        'text': 'That sounds perfect! Are you free for a session tomorrow?',
        'isMe': false,
      },
    ],
    'ch_2': [
      {'text': 'Thank you for the photography tips!', 'isMe': false},
      {'text': 'You’re welcome — happy to help.', 'isMe': true},
    ],
    'ch_3': [
      {
        'text': 'Hey, are you free for the Python swap tomorrow?',
        'isMe': false,
      },
      {'text': 'Yes, I’m available in the afternoon.', 'isMe': true},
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

  List<Map<String, dynamic>> getMessages(String chatId) {
    return _conversations[chatId] ?? [];
  }

  void sendMessage(String chatId, String message) {
    if (message.trim().isEmpty) return;

    final chat = getChat(chatId);
    if (chat == null) return;

    _conversations.putIfAbsent(chatId, () => []).add({
      'text': message.trim(),
      'isMe': true,
    });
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
