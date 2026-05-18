import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:skill_swap_project/providers/profile_provider.dart';

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  late TextEditingController nameController;
  late TextEditingController bioController;

  String selectedOfferSkill = 'Bengali';
  String selectedLearnSkill = 'Python';

  final List<String> skillsList = [
    'Bengali',
    'English',
    'Math',
    'Video Editing',
    'Python',
    'Flutter',
    'Web Development',
  ];

  @override
  void initState() {
    super.initState();
    final profile = Provider.of<ProfileProvider>(
      context,
      listen: false,
    ).profileData;
    nameController = TextEditingController(text: profile?.name ?? 'Priya Nair');
    bioController = TextEditingController(
      text: profile?.name != null
          ? '${profile!.name} is available to teach ${profile.teachesSkill} and learn ${profile.learnsSkill}.'
          : 'Yoga instructor with 8 years of experience. I love sharing mindfulness practices with my community.',
    );
    selectedOfferSkill = profile?.teachesSkill ?? 'Bengali';
    selectedLearnSkill = profile?.learnsSkill ?? 'Python';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFCFAF6),
      appBar: AppBar(
        backgroundColor: const Color(0xFFFCFAF6),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back_ios,
            color: Color(0xFF222222),
            size: 20,
          ),
          onPressed: () => Navigator.pop(context),
        ),
        centerTitle: true,
        title: const Text(
          "Edit Profile",
          style: TextStyle(
            color: Color(0xFF222222),
            fontWeight: FontWeight.bold,
            fontSize: 22,
            fontFamily: 'Times New Roman',
          ),
        ),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24.0),
          child: Center(
            child: SingleChildScrollView(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Stack(
                    children: [
                      Container(
                        width: 110,
                        height: 110,
                        decoration: const BoxDecoration(
                          color: Color(0xFF7CB686),
                          shape: BoxShape.circle,
                        ),
                        child: const Center(
                          child: Text(
                            "P",
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 50,
                              fontWeight: FontWeight.bold,
                              fontFamily: 'Times New Roman',
                            ),
                          ),
                        ),
                      ),
                      Positioned(
                        bottom: 0,
                        right: 0,
                        child: Container(
                          padding: const EdgeInsets.all(8),
                          decoration: const BoxDecoration(
                            color: Color(0xFF4C8E63),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.camera_alt_outlined,
                            color: Colors.white,
                            size: 20,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 32),
                  Container(
                    padding: const EdgeInsets.all(24.0),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(color: const Color(0xFFEFEFEF)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          "Full Name",
                          style: TextStyle(
                            fontSize: 14,
                            fontFamily: 'Times New Roman',
                            color: Colors.grey,
                          ),
                        ),
                        const SizedBox(height: 6),
                        TextField(
                          controller: nameController,
                          decoration: InputDecoration(
                            hintText: "Enter your full name",
                            prefixIcon: const Icon(
                              Icons.person_outline,
                              color: Colors.grey,
                            ),
                            filled: true,
                            fillColor: const Color(0xFFF7F5F0),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide.none,
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        const Text(
                          "Bio",
                          style: TextStyle(
                            fontSize: 14,
                            fontFamily: 'Times New Roman',
                            color: Colors.grey,
                          ),
                        ),
                        const SizedBox(height: 6),
                        TextField(
                          controller: bioController,
                          maxLines: 3,
                          decoration: InputDecoration(
                            hintText: "Tell us about yourself",
                            prefixIcon: const Padding(
                              padding: EdgeInsets.only(bottom: 40.0),
                              child: Icon(
                                Icons.info_outline,
                                color: Colors.grey,
                              ),
                            ),
                            filled: true,
                            fillColor: const Color(0xFFF7F5F0),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide.none,
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        const Text(
                          "What can you teach?",
                          style: TextStyle(
                            fontSize: 14,
                            fontFamily: 'Times New Roman',
                            color: Colors.grey,
                          ),
                        ),
                        const SizedBox(height: 6),
                        DropdownButtonFormField<String>(
                          initialValue: selectedOfferSkill,
                          decoration: InputDecoration(
                            prefixIcon: const Icon(
                              Icons.school_outlined,
                              color: Colors.grey,
                            ),
                            filled: true,
                            fillColor: const Color(0xFFF7F5F0),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide.none,
                            ),
                          ),
                          items: skillsList
                              .map(
                                (skill) => DropdownMenuItem(
                                  value: skill,
                                  child: Text(skill),
                                ),
                              )
                              .toList(),
                          onChanged: (value) =>
                              setState(() => selectedOfferSkill = value!),
                        ),
                        const SizedBox(height: 16),
                        const Text(
                          "What do you want to learn?",
                          style: TextStyle(
                            fontSize: 14,
                            fontFamily: 'Times New Roman',
                            color: Colors.grey,
                          ),
                        ),
                        const SizedBox(height: 6),
                        DropdownButtonFormField<String>(
                          initialValue: selectedLearnSkill,
                          decoration: InputDecoration(
                            prefixIcon: const Icon(
                              Icons.search_outlined,
                              color: Colors.grey,
                            ),
                            filled: true,
                            fillColor: const Color(0xFFF7F5F0),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide.none,
                            ),
                          ),
                          items: skillsList
                              .map(
                                (skill) => DropdownMenuItem(
                                  value: skill,
                                  child: Text(skill),
                                ),
                              )
                              .toList(),
                          onChanged: (value) => setState(
                            () => value == null
                                ? null
                                : selectedLearnSkill = value,
                          ),
                        ),
                        const SizedBox(height: 32),
                        SizedBox(
                          width: double.infinity,
                          height: 54,
                          child: ElevatedButton(
                            onPressed: () {
                              Provider.of<ProfileProvider>(
                                context,
                                listen: false,
                              ).updateProfile(
                                name: nameController.text,
                                teachesSkill: selectedOfferSkill,
                                learnsSkill: selectedLearnSkill,
                              );
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text(
                                    "Profile Updated Successfully!",
                                  ),
                                ),
                              );
                              Navigator.pop(context);
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF4C8E63),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(30),
                              ),
                            ),
                            child: const Text(
                              "Save Changes",
                              style: TextStyle(
                                fontFamily: 'Times New Roman',
                                fontSize: 18,
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
