class ChatModel {
  final String id;
  final String senderName;
  final String lastMessage;
  final String time;
  final int unreadCount;

  ChatModel({
    required this.id,
    required this.senderName,
    required this.lastMessage,
    required this.time,
    required this.unreadCount,
  });

  factory ChatModel.fromJson(Map<String, dynamic> json) {
    return ChatModel(
      id: json['id'] ?? '',
      senderName: json['senderName'] ?? '',
      lastMessage: json['lastMessage'] ?? '',
      time: json['time'] ?? '',
      unreadCount: json['unreadCount'] ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'senderName': senderName,
      'lastMessage': lastMessage,
      'time': time,
      'unreadCount': unreadCount,
    };
  }
}
