import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:skill_swap_project/providers/discover_provider.dart';

class DiscoverScreen extends StatefulWidget {
  const DiscoverScreen({super.key});

  @override
  State<DiscoverScreen> createState() => _DiscoverScreenState();
}

class _DiscoverScreenState extends State<DiscoverScreen> {
  final TextEditingController _searchController = TextEditingController();
  final TextEditingController _skillNameController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();
  String _selectedPostCategory = 'General';
  String _selectedPostType = 'Swap';

  @override
  void initState() {
    super.initState();
    _searchController.addListener(() {
      context.read<DiscoverProvider>().setSearchQuery(_searchController.text);
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<DiscoverProvider>().fetchDiscoverSkills();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    _skillNameController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<DiscoverProvider>();

    return Scaffold(
      backgroundColor: Colors.grey.shade50,
      appBar: AppBar(
        title: const Text(
          'Discover Skills',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        elevation: 0,
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Search skills or people',
                prefixIcon: const Icon(Icons.search, color: Colors.grey),
                filled: true,
                fillColor: Colors.white,
                contentPadding: const EdgeInsets.symmetric(horizontal: 16),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(18),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),
          _buildCategoryFilter(provider),
          Expanded(
            child: provider.isLoading
                ? const Center(child: CircularProgressIndicator())
                : provider.skills.isEmpty
                ? const Center(
                    child: Text(
                      'No matching skills found',
                      style: TextStyle(fontFamily: 'Times New Roman'),
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: provider.skills.length,
                    itemBuilder: (context, index) =>
                        _SkillCard(item: provider.skills[index]),
                  ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _showCreateSwapSheet,
        backgroundColor: const Color(0xFF4C8E63),
        icon: const Icon(Icons.add),
        label: const Text('New Post'),
      ),
    );
  }

  void _showCreateSwapSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) {
        return Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(sheetContext).viewInsets.bottom,
          ),
          child: Container(
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
            ),
            padding: const EdgeInsets.all(24),
            child: StatefulBuilder(
              builder: (context, setSheetState) {
                return Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Create a New Skill Post',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        fontFamily: 'Times New Roman',
                      ),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: ChoiceChip(
                            label: const Text('Swap'),
                            selected: _selectedPostType == 'Swap',
                            onSelected: (selected) {
                              if (selected) {
                                setSheetState(() => _selectedPostType = 'Swap');
                              }
                            },
                            selectedColor: const Color(0xFFE8F5E9),
                            labelStyle: TextStyle(
                              color: _selectedPostType == 'Swap'
                                  ? const Color(0xFF4C8E63)
                                  : Colors.black,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: ChoiceChip(
                            label: const Text('Free Learning'),
                            selected: _selectedPostType == 'Free Learning',
                            onSelected: (selected) {
                              if (selected) {
                                setSheetState(
                                  () => _selectedPostType = 'Free Learning',
                                );
                              }
                            },
                            selectedColor: const Color(0xFFE8F5E9),
                            labelStyle: TextStyle(
                              color: _selectedPostType == 'Free Learning'
                                  ? const Color(0xFF4C8E63)
                                  : Colors.black,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _skillNameController,
                      decoration: const InputDecoration(
                        labelText: 'Skill or offer',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<String>(
                      initialValue: _selectedPostCategory,
                      decoration: const InputDecoration(
                        labelText: 'Category',
                        border: OutlineInputBorder(),
                      ),
                      items: const [
                        DropdownMenuItem(
                          value: 'General',
                          child: Text('General'),
                        ),
                        DropdownMenuItem(
                          value: 'Development',
                          child: Text('Development'),
                        ),
                        DropdownMenuItem(
                          value: 'Design',
                          child: Text('Design'),
                        ),
                        DropdownMenuItem(
                          value: 'Marketing',
                          child: Text('Marketing'),
                        ),
                        DropdownMenuItem(
                          value: 'Language',
                          child: Text('Language'),
                        ),
                        DropdownMenuItem(value: 'Music', child: Text('Music')),
                      ],
                      onChanged: (value) {
                        if (value != null) {
                          setSheetState(() => _selectedPostCategory = value);
                        }
                      },
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _descriptionController,
                      maxLines: 3,
                      decoration: const InputDecoration(
                        labelText: 'Short description',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 20),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF4C8E63),
                        ),
                        onPressed: () async {
                          final title = _skillNameController.text.trim();
                          final description = _descriptionController.text
                              .trim();
                          if (title.isEmpty) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Please enter a skill name.'),
                              ),
                            );
                            return;
                          }

                          final success = await context
                              .read<DiscoverProvider>()
                              .createSkillPost(
                                skillName: title,
                                category: _selectedPostCategory,
                                description: description,
                                postType: _selectedPostType,
                              );

                          if (!mounted) return;
                          if (!context.mounted) return;
                          Navigator.pop(sheetContext);
                          _skillNameController.clear();
                          _descriptionController.clear();
                          if (!context.mounted) return;
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                success
                                    ? '$_selectedPostType post published to Discover.'
                                    : 'Failed to publish post.',
                              ),
                            ),
                          );
                        },
                        child: const Text(
                          'Publish Post',
                          style: TextStyle(color: Colors.white),
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        );
      },
    );
  }

  Widget _buildCategoryFilter(DiscoverProvider provider) {
    return SizedBox(
      height: 60,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: provider.categories.length,
        separatorBuilder: (_, __) => const SizedBox(width: 10),
        itemBuilder: (context, index) {
          final cat = provider.categories[index];
          return FilterChip(
            label: Text(cat),
            selected: provider.selectedCategory == cat,
            onSelected: (_) => provider.setCategory(cat),
            selectedColor: Colors.blue.shade100,
            checkmarkColor: Colors.blue,
          );
        },
      ),
    );
  }
}

class _SkillCard extends StatelessWidget {
  final Map<String, dynamic> item;
  const _SkillCard({required this.item});

  @override
  Widget build(BuildContext context) {
    final user = item['users'] ?? {};
    final skillName = item['skill_name']?.toString() ?? 'Skill';
    final category = item['category']?.toString() ?? 'General';
    final postType = item['post_type']?.toString() ?? 'Swap';
    final description =
        item['description']?.toString() ?? 'Open to skill exchange';
    final location = item['location']?.toString() ?? 'Nearby';

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFEFEFEF)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 22,
                backgroundColor: const Color(0xFF7CB686),
                child: Text(
                  (user['name'] ?? 'U').toString().isNotEmpty
                      ? (user['name'] ?? 'U').toString()[0].toUpperCase()
                      : 'U',
                  style: const TextStyle(color: Colors.white),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      user['name'] ?? 'User',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontFamily: 'Times New Roman',
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      location,
                      style: const TextStyle(
                        color: Colors.grey,
                        fontFamily: 'Times New Roman',
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Text(
            skillName,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              fontFamily: 'Times New Roman',
            ),
          ),
          const SizedBox(height: 6),
          Text(
            description,
            style: TextStyle(
              color: Colors.grey.shade700,
              fontFamily: 'Times New Roman',
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFFE8F5E9),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  category,
                  style: const TextStyle(
                    color: Color(0xFF4C8E63),
                    fontWeight: FontWeight.bold,
                    fontFamily: 'Times New Roman',
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: Colors.grey.shade100,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  postType,
                  style: const TextStyle(
                    color: Colors.black87,
                    fontWeight: FontWeight.bold,
                    fontFamily: 'Times New Roman',
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () => _handleRequest(context, 'Help'),
                  child: const Text('Ask Help'),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: FilledButton(
                  onPressed: () => _handleRequest(context, 'Swap'),
                  child: const Text('Offer Swap'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _handleRequest(BuildContext context, String type) async {
    final provider = context.read<DiscoverProvider>();
    final success = await provider.sendRequest(
      item['user_id'],
      item['skill_name'],
      type,
    );

    if (!context.mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(success ? "Request Sent!" : "Failed")),
    );
  }
}
