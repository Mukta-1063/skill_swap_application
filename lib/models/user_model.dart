class UserModel {
  final String id;
  final String name;
  final String email;
  final String location;
  final String bio;
  final double tokens;
  final int successfulSwaps;
  final String teachesSkill;
  final String learnsSkill;

  UserModel({
    required this.id,
    required this.name,
    required this.email,
    required this.location,
    required this.bio,
    required this.tokens,
    required this.successfulSwaps,
    required this.teachesSkill,
    required this.learnsSkill,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      email: json['email'] ?? '',
      location: json['location'] ?? '',
      bio: json['bio'] ?? '',
      tokens: (json['wallet_balance'] ?? json['tokens'] ?? 0.0).toDouble(),
      successfulSwaps: json['successful_swaps'] ?? json['successfulSwaps'] ?? 0,
      teachesSkill: json['teaches_skill'] ?? json['teachesSkill'] ?? '',
      learnsSkill: json['learns_skill'] ?? json['learnsSkill'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'location': location,
      'bio': bio,
      'wallet_balance': tokens,
      'successful_swaps': successfulSwaps,
      'teaches_skill': teachesSkill,
      'learns_skill': learnsSkill,
    };
  }
}
