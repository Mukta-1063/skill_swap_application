import 'package:flutter/material.dart';
import 'package:skill_swap_project/models/notification_model.dart';

class NotificationProvider with ChangeNotifier {
  final List<NotificationModel> _notifications = [
    NotificationModel(
      id: "nt_1",
      title: "New Swap Request",
      body: "Anika Rahman wants to learn Spoken English from you.",
      type: "swap_request",
      timestamp: DateTime.now().subtract(const Duration(minutes: 30)),
      isRead: false,
    ),
    NotificationModel(
      id: "nt_2",
      title: "Tokens Credited",
      body: "You have received 5.0 tokens for completing a swap.",
      type: "token_update",
      timestamp: DateTime.now().subtract(const Duration(hours: 2)),
      isRead: true,
    ),
  ];

  List<NotificationModel> get notifications => _notifications;
  int get unreadCount => _notifications.where((n) => !n.isRead).length;

  void markAsRead(String id) {
    final index = _notifications.indexWhere((n) => n.id == id);
    if (index != -1) {
      final current = _notifications[index];
      _notifications[index] = NotificationModel(
        id: current.id,
        title: current.title,
        body: current.body,
        type: current.type,
        timestamp: current.timestamp,
        isRead: true,
      );
      notifyListeners();
    }
  }
}
