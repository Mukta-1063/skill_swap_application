import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/chat_model.dart';

class ChatProvider with ChangeNotifier {
  final _supabase = Supabase.instance.client;
  List<ChatModel> _chats = [];
  final Map<String, List<Map<String, dynamic>>> _conversations = {};
  bool _isLoading = false;

  List<ChatModel> get chats => _chats;
  bool get isLoading => _isLoading;

  List<Map<String, dynamic>> getMessages(String swapId) =>
      _conversations[swapId] ?? [];

  Future<void> fetchChats() async {
    final userId = _supabase.auth.currentUser?.id;
    if (userId == null) return;
    _isLoading = true;
    notifyListeners();

    try {
      final response = await _supabase
          .from('swaps')
          .select('id, sender_id, receiver_id, skill_name, status')
          .or('sender_id.eq.$userId,receiver_id.eq.$userId')
          .eq('status', 'Accepted');

      final swaps = List<Map<String, dynamic>>.from(response);
      final userIds = swaps
          .expand((s) => [s['sender_id'], s['receiver_id']])
          .whereType<String>()
          .where((id) => id != userId)
          .toSet()
          .toList();

      final userMap = <String, Map<String, dynamic>>{};
      if (userIds.isNotEmpty) {
        final users = await _supabase
            .from('users')
            .select('id, name')
            .filter('id', 'in', userIds);
        for (final u in List<Map<String, dynamic>>.from(users)) {
          userMap[u['id']] = u;
        }
      }

      _chats = swaps.map((swap) {
        final partnerId = swap['sender_id'] == userId
            ? swap['receiver_id']
            : swap['sender_id'];
        final partnerName = userMap[partnerId]?['name'] ?? 'User';
        final msgs = _conversations[swap['id']] ?? [];
        final lastMsg = msgs.isNotEmpty
            ? msgs.last['content']?.toString() ?? ''
            : 'Tap to start chatting';
        return ChatModel(
          id: swap['id'],
          senderName: partnerName,
          lastMessage: lastMsg,
          time: '',
          unreadCount: 0,
        );
      }).toList();
    } catch (e) {
      debugPrint('fetchChats error: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Discover থেকে direct message — accepted swap খোঁজে, না থাকলে create করে
  Future<String?> getOrCreateDirectChat(String otherUserId, String skillName) async {
    final userId = _supabase.auth.currentUser?.id;
    if (userId == null || userId == otherUserId) return null;

    try {
      // আগে existing accepted swap আছে কিনা দেখো
      final existing = await _supabase
          .from('swaps')
          .select('id')
          .or('and(sender_id.eq.$userId,receiver_id.eq.$otherUserId),and(sender_id.eq.$otherUserId,receiver_id.eq.$userId)')
          .eq('status', 'Accepted')
          .maybeSingle();

      if (existing != null) return existing['id']?.toString();

      // না থাকলে নতুন accepted swap create করো (direct message এর জন্য)
      final inserted = await _supabase
          .from('swaps')
          .insert({
            'sender_id': userId,
            'receiver_id': otherUserId,
            'skill_name': skillName,
            'status': 'Accepted',
            'request_type': 'Message',
          })
          .select('id')
          .single();

      return inserted['id']?.toString();
    } catch (e) {
      debugPrint('getOrCreateDirectChat error: $e');
      return null;
    }
  }

  Future<void> fetchMessages(String swapId) async {
    try {
      final response = await _supabase
          .from('messages')
          .select('id, sender_id, content, created_at')
          .eq('swap_id', swapId)
          .order('created_at', ascending: true);

      final userId = _supabase.auth.currentUser?.id;
      _conversations[swapId] = List<Map<String, dynamic>>.from(response)
          .map((m) => {
                'id': m['id'],
                'content': m['content'],
                'isMe': m['sender_id'] == userId,
                'created_at': m['created_at'],
              })
          .toList();
      notifyListeners();
    } catch (e) {
      debugPrint('fetchMessages error: $e');
    }
  }

  Future<void> sendMessage(String swapId, String content) async {
    final userId = _supabase.auth.currentUser?.id;
    if (userId == null || content.trim().isEmpty) return;

    try {
      await _supabase.from('messages').insert({
        'swap_id': swapId,
        'sender_id': userId,
        'content': content.trim(),
      });
      await fetchMessages(swapId);

      final idx = _chats.indexWhere((c) => c.id == swapId);
      if (idx != -1) {
        final c = _chats[idx];
        _chats[idx] = ChatModel(
          id: c.id,
          senderName: c.senderName,
          lastMessage: content.trim(),
          time: 'Just now',
          unreadCount: 0,
        );
        notifyListeners();
      }
    } catch (e) {
      debugPrint('sendMessage error: $e');
    }
  }

  void subscribeToMessages(String swapId) {
    _supabase
        .channel('messages:$swapId')
        .onPostgresChanges(
          event: PostgresChangeEvent.insert,
          schema: 'public',
          table: 'messages',
          filter: PostgresChangeFilter(
            type: PostgresChangeFilterType.eq,
            column: 'swap_id',
            value: swapId,
          ),
          callback: (payload) async {
            await fetchMessages(swapId);
          },
        )
        .subscribe();
  }

  void unsubscribeFromMessages(String swapId) {
    _supabase.channel('messages:$swapId').unsubscribe();
  }
}
