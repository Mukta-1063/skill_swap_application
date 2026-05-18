import 'package:flutter/material.dart';
import 'package:skill_swap_project/models/skill_model.dart';

class SkillProvider with ChangeNotifier {
  final List<SkillModel> _skillsList = [
    SkillModel(
      id: "sk_1",
      ownerName: "Rahat Karim",
      distance: "0.5 km away",
      teaches: "Python Development",
      learns: "UI/UX Design",
      category: "Technology",
    ),
    SkillModel(
      id: "sk_2",
      ownerName: "Anika Rahman",
      distance: "1.2 km away",
      teaches: "Photography & Editing",
      learns: "Spoken English",
      category: "Languages",
    ),
    SkillModel(
      id: "sk_3",
      ownerName: "Tanvir Ahmed",
      distance: "2.0 km away",
      teaches: "Cooking Basics",
      learns: "Guitar Lessons",
      category: "Cooking",
    ),
  ];

  List<SkillModel> get allSkills => _skillsList;

  void addNewSkillOffer(SkillModel skill) {
    _skillsList.insert(0, skill);
    notifyListeners();
  }

  List<SkillModel> getSkillsByCategory(String category) {
    if (category == "All") {
      return _skillsList;
    }
    return _skillsList.where((skill) => skill.category == category).toList();
  }
}
