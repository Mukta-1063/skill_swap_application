class SwapModel {
  final String id;
  final String senderId;
  final String receiverId;
  final String skillName;
  final String status;
  final int tokenValue;
  final DateTime createdAt;
  final String? partnerName;

  SwapModel({
    required this.id,
    required this.senderId,
    required this.receiverId,
    required this.skillName,
    required this.status,
    required this.tokenValue,
    required this.createdAt,
    this.partnerName,
  });

  factory SwapModel.fromJson(Map<String, dynamic> json, String currentUserId) {
    final senderData = json['profiles'] as Map<String, dynamic>?;
    final receiverData = json['receiver'] as Map<String, dynamic>?;

    String? calculatedPartnerName;
    if (json['sender_id'] == currentUserId) {
      calculatedPartnerName = receiverData != null
          ? receiverData['name'] as String?
          : null;
    } else {
      calculatedPartnerName = senderData != null
          ? senderData['name'] as String?
          : null;
    }

    return SwapModel(
      id: json['id'] as String,
      senderId: json['sender_id'] as String,
      receiverId: json['receiver_id'] as String,
      skillName: json['skill_name'] as String,
      status: json['status'] as String,
      tokenValue: json['token_value'] is int
          ? json['token_value'] as int
          : int.tryParse(json['token_value']?.toString() ?? '0') ?? 0,
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'] as String)
          : DateTime.now(),
      partnerName: calculatedPartnerName,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'sender_id': senderId,
      'receiver_id': receiverId,
      'skill_name': skillName,
      'status': status,
      'token_value': tokenValue,
      'created_at': createdAt.toIso8601String(),
    };
  }
}
