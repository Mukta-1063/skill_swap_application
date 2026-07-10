import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/notification_model.dart';

class NotificationProvider with ChangeNotifier {
  final _supabase = Supabase.instance.client;
  final List<NotificationModel> _notifications = [];
  bool _notificationsEnabled = true;
  ThemeMode _themeMode = ThemeMode.system;

  List<NotificationModel> get notifications => _notifications;
  int get unreadCount => _notifications.where((n) => !n.isRead).length;
  bool get notificationsEnabled => _notificationsEnabled;
  ThemeMode get themeMode => _themeMode;

  void setThemeMode(String theme) {
    if (theme == 'Light Mode') {
      _themeMode = ThemeMode.light;
    } else if (theme == 'Dark Mode') {
      _themeMode = ThemeMode.dark;
    } else {
      _themeMode = ThemeMode.system;
    }
    notifyListeners();
  }

  void toggleNotifications(bool value) {
    _notificationsEnabled = value;
    notifyListeners();
  }

  void subscribeToNotifications() {
    final userId = _supabase.auth.currentUser?.id;
    if (userId == null) return;

    _supabase
        .channel('swaps:receiver:$userId')
        .onPostgresChanges(
          event: PostgresChangeEvent.insert,
          schema: 'public',
          table: 'swaps',
          filter: PostgresChangeFilter(
            type: PostgresChangeFilterType.eq,
            column: 'receiver_id',
            value: userId,
          ),
          callback: (payload) {
            if (!_notificationsEnabled) return;
            final data = payload.newRecord;
            final type = data['request_type']?.toString() ?? 'Swap';
            final skill = data['skill_name']?.toString() ?? 'a skill';
            _notifications.insert(
              0,
              NotificationModel(
                id: data['id']?.toString() ?? DateTime.now().toString(),
                title: type == 'Help' ? 'New Help Request' : 'New Swap Request',
                body: 'Someone wants to ${type == 'Help' ? 'get help with' : 'swap'} $skill.',
                type: 'swap_request',
                timestamp: DateTime.now(),
                isRead: false,
              ),
            );
            notifyListeners();
          },
        )
        .onPostgresChanges(
          event: PostgresChangeEvent.update,
          schema: 'public',
          table: 'swaps',
          filter: PostgresChangeFilter(
            type: PostgresChangeFilterType.eq,
            column: 'sender_id',
            value: userId,
          ),
          callback: (payload) {
            if (!_notificationsEnabled) return;
            final data = payload.newRecord;
            final status = data['status']?.toString() ?? '';
            if (status == 'Accepted' || status == 'Rejected') {
              _notifications.insert(
                0,
                NotificationModel(
                  id: '${data['id']}_$status',
                  title: 'Swap $status',
                  body: 'Your swap request was $status.',
                  type: 'swap_update',
                  timestamp: DateTime.now(),
                  isRead: false,
                ),
              );
              notifyListeners();
            }
          },
        )
        .subscribe();
  }

  void unsubscribeFromNotifications() {
    final userId = _supabase.auth.currentUser?.id;
    if (userId == null) return;
    _supabase.channel('swaps:receiver:$userId').unsubscribe();
  }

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

  void markAllAsRead() {
    for (int i = 0; i < _notifications.length; i++) {
      final n = _notifications[i];
      _notifications[i] = NotificationModel(
        id: n.id,
        title: n.title,
        body: n.body,
        type: n.type,
        timestamp: n.timestamp,
        isRead: true,
      );
    }
    notifyListeners();
  }
}
