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
  late TextEditingController teachesSkillController;
  late TextEditingController learnsSkillController;

  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    final profile = Provider.of<ProfileProvider>(
      context,
      listen: false,
    ).profileData;

    nameController = TextEditingController(text: profile?.name ?? '');
    bioController = TextEditingController(text: profile?.bio ?? '');

    teachesSkillController = TextEditingController(
      text: profile?.teachesSkill ?? '',
    );
    learnsSkillController = TextEditingController(
      text: profile?.learnsSkill ?? '',
    );
  }

  @override
  void dispose() {
    nameController.dispose();
    bioController.dispose();
    teachesSkillController.dispose();
    learnsSkillController.dispose();
    super.dispose();
  }

  Future<void> _handleSaveChanges() async {
    if (nameController.text.trim().isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("Name is required!")));
      return;
    }

    setState(() => _isSaving = true);

    try {
      await Provider.of<ProfileProvider>(context, listen: false).updateProfile(
        name: nameController.text.trim(),
        bio: bioController.text.trim(),
        teachesSkill: teachesSkillController.text.trim(),
        learnsSkill: learnsSkillController.text.trim(),
      );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Profile Updated Successfully!"),
            backgroundColor: Color(0xFF4C8E63),
          ),
        );
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text("Error: $e")));
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFCFAF6),
      appBar: AppBar(
        title: const Text(
          "Edit Profile",
          style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.black),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          children: [
            _buildField(
              "Full Name",
              nameController,
              Icons.person_outline,
              "Enter name",
            ),
            const SizedBox(height: 16),
            _buildField(
              "Bio",
              bioController,
              Icons.info_outline,
              "Tell us about yourself",
              maxLines: 3,
            ),
            const SizedBox(height: 16),
            _buildField(
              "Skills to Teach",
              teachesSkillController,
              Icons.school_outlined,
              "Flutter, UI Design, etc.",
            ),
            const SizedBox(height: 16),
            _buildField(
              "Skills to Learn",
              learnsSkillController,
              Icons.search_outlined,
              "Python, Guitar, etc.",
            ),
            const SizedBox(height: 32),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: _isSaving ? null : _handleSaveChanges,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF4C8E63),
                  shape: const StadiumBorder(),
                ),
                child: _isSaving
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Text(
                        "Save Changes",
                        style: TextStyle(color: Colors.white),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildField(
    String label,
    TextEditingController controller,
    IconData icon,
    String hint, {
    int maxLines = 1,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            color: Colors.grey,
          ),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: controller,
          maxLines: maxLines,
          decoration: InputDecoration(
            hintText: hint,
            prefixIcon: Icon(icon),
            filled: true,
            fillColor: Colors.white,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide.none,
            ),
          ),
        ),
      ],
    );
  }
}
