class SkillModel {
  final String id;
  final String ownerName;
  final String distance;
  final String teaches;
  final String learns;
  final String category;

  SkillModel({
    required this.id,
    required this.ownerName,
    required this.distance,
    required this.teaches,
    required this.learns,
    required this.category,
  });

  factory SkillModel.fromJson(Map<String, dynamic> json) {
    return SkillModel(
      id: json['id'] ?? '',
      ownerName: json['ownerName'] ?? '',
      distance: json['distance'] ?? '',
      teaches: json['teaches'] ?? '',
      learns: json['learns'] ?? '',
      category: json['category'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'ownerName': ownerName,
      'distance': distance,
      'teaches': teaches,
      'learns': learns,
      'category': category,
    };
  }
}
