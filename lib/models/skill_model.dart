class SkillModel {
  final String id;
  final String title;
  final String description;
  final String category;
  final String createdBy;
  final DateTime? createdAt;

  SkillModel({
    required this.id,
    required this.title,
    required this.description,
    required this.category,
    required this.createdBy,
    this.createdAt,
  });

  factory SkillModel.fromJson(Map<String, dynamic> json) {
    return SkillModel(
      id: json['id'] ?? '',
      title: json['title'] ?? '',
      description: json['description'] ?? '',
      category: json['category'] ?? '',
      createdBy: json['created_by'] ?? '',
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'] as String)
          : null,
    );
  }
}
