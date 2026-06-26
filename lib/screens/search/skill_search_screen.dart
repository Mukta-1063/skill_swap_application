import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/skill_provider.dart';

class SkillSearchScreen extends StatefulWidget {
  const SkillSearchScreen({super.key});

  @override
  State<SkillSearchScreen> createState() => _SkillSearchScreenState();
}

class _SkillSearchScreenState extends State<SkillSearchScreen> {
  final _searchController = TextEditingController();
  List<String> categories = [
    'All',
    'Development',
    'Design',
    'Languages',
    'Music',
    'Fitness',
  ];
  String selectedCategory = 'All';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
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
        title: const Text(
          "Search Skills",
          style: TextStyle(
            color: Color(0xFF222222),
            fontWeight: FontWeight.bold,
            fontSize: 22,
          ),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16.0),
        child: Column(
          children: [
            TextField(
              controller: _searchController,
              onChanged: (value) => setState(() {}),
              decoration: InputDecoration(
                hintText: "Search for skills...",
                prefixIcon: const Icon(Icons.search, color: Color(0xFF4C8E63)),
                filled: true,
                fillColor: const Color(0xFFF7F5F0),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
            const SizedBox(height: 16),
            Expanded(
              child: Consumer<SkillProvider>(
                builder: (context, provider, child) {
                  // এখানে সেকেন্ড ব্র্যাকেট ব্যবহার করা হয়েছে (এরর ফিক্সড)
                  if (provider.isLoading) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  final results = provider.allSkills.where((skill) {
                    final title =
                        skill['title']?.toString().toLowerCase() ?? '';
                    return title.contains(_searchController.text.toLowerCase());
                  }).toList();

                  // এখানেও সেকেন্ড ব্র্যাকেট ব্যবহার করা হয়েছে (এরর ফিক্সড)
                  if (results.isEmpty) {
                    return const Center(child: Text("No skills found."));
                  }

                  return ListView.builder(
                    itemCount: results.length,
                    itemBuilder: (context, index) {
                      return ListTile(
                        title: Text(results[index]['title']),
                        subtitle: Text(
                          results[index]['description'] ?? 'No description',
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
