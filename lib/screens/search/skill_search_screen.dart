import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:skill_swap_project/providers/skill_provider.dart';

class SkillSearchScreen extends StatefulWidget {
  const SkillSearchScreen({super.key});

  @override
  State<SkillSearchScreen> createState() => _SkillSearchScreenState();
}

class _SkillSearchScreenState extends State<SkillSearchScreen> {
  final _searchController = TextEditingController();

  final List<String> categories = [
    'All',
    'Development',
    'Design',
    'Languages',
    'Music',
    'Fitness',
    'Marketing',
    'Business',
    'Photography',
    'Cooking',
    'Writing',
  ];

  String selectedCategory = 'All';
  String selectedType = 'Skills';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<SkillProvider>().fetchSkills();
    });
  }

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
          "Search & Explore",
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
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                _buildTypeButton("Skills"),
                const SizedBox(width: 12),
                _buildTypeButton("Swaps"),
              ],
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _searchController,
              onChanged: (value) => setState(() {}),
              decoration: InputDecoration(
                hintText: "Search for $selectedType...",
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
            SizedBox(
              height: 40,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: categories.length,
                itemBuilder: (context, index) {
                  final category = categories[index];
                  final isSelected = category == selectedCategory;
                  return Padding(
                    padding: const EdgeInsets.only(right: 8.0),
                    child: ChoiceChip(
                      label: Text(category),
                      selected: isSelected,
                      selectedColor: const Color(0xFF4C8E63),
                      backgroundColor: const Color(0xFFF7F5F0),
                      labelStyle: TextStyle(
                        color: isSelected ? Colors.white : Colors.black87,
                        fontWeight: isSelected
                            ? FontWeight.bold
                            : FontWeight.normal,
                      ),
                      onSelected: (bool selected) {
                        setState(() {
                          selectedCategory = category;
                        });
                      },
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 16),
            Expanded(
              child: Consumer<SkillProvider>(
                builder: (context, provider, child) {
                  if (provider.isLoading) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  if (provider.skills.isEmpty) {
                    return const Center(
                      child: Text(
                        "Database/Provider list is completely EMPTY!\nCheck Supabase connection or main.dart setup.",
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Colors.red,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    );
                  }

                  final results = provider.skills.where((item) {
                    final title = item.title.toLowerCase();
                    final matchesSearch = title.contains(
                      _searchController.text.toLowerCase(),
                    );

                    final itemCategory = item.category.trim().toLowerCase();
                    final currentSelectedCategory = selectedCategory
                        .trim()
                        .toLowerCase();

                    final matchesCategory =
                        currentSelectedCategory == 'all' ||
                        itemCategory.contains(currentSelectedCategory) ||
                        currentSelectedCategory.contains(itemCategory);

                    return matchesSearch && matchesCategory;
                  }).toList();

                  if (results.isEmpty) {
                    return Center(
                      child: Text(
                        "No $selectedType found in $selectedCategory category.",
                      ),
                    );
                  }

                  return ListView.builder(
                    itemCount: results.length,
                    itemBuilder: (context, index) {
                      final skill = results[index];
                      return Card(
                        margin: const EdgeInsets.symmetric(vertical: 6),
                        color: const Color(0xFFF7F5F0),
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: ListTile(
                          title: Text(
                            skill.title,
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          subtitle: Text(skill.description),
                          trailing: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(
                                0xFF4C8E63,
                              ).withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              skill.category,
                              style: const TextStyle(
                                color: Color(0xFF4C8E63),
                                fontSize: 12,
                              ),
                            ),
                          ),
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

  Widget _buildTypeButton(String type) {
    final isSelected = selectedType == type;
    return Expanded(
      child: GestureDetector(
        onTap: () {
          setState(() {
            selectedType = type;
          });
        },
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: isSelected
                ? const Color(0xFF4C8E63)
                : const Color(0xFFF7F5F0),
            borderRadius: BorderRadius.circular(12),
            border: isSelected ? null : Border.all(color: Colors.grey.shade300),
          ),
          child: Center(
            child: Text(
              type,
              style: TextStyle(
                color: isSelected ? Colors.white : Colors.black87,
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
