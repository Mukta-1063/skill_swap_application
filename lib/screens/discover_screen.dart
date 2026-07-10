import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:skill_swap_project/providers/chat_provider.dart';
import 'package:skill_swap_project/providers/discover_provider.dart';
import 'package:skill_swap_project/screens/chat/chat_room_screen.dart';

class DiscoverScreen extends StatefulWidget {
  const DiscoverScreen({super.key});

  @override
  State<DiscoverScreen> createState() => _DiscoverScreenState();
}

class _DiscoverScreenState extends State<DiscoverScreen> {
  final TextEditingController _searchController = TextEditingController();
  final TextEditingController _skillNameController = TextEditingController();
  final TextEditingController _wantToLearnController = TextEditingController();
  final TextEditingController _customCategoryController =
      TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();

  String _selectedPostCategory = 'Technology';
  String _selectedPostType = 'Swap';
  String? _topicWarning;
  bool _useCustomCategory = false;

  static const List<String> _allCategories = [
    'Technology',
    'Programming',
    'Web Development',
    'Mobile Development',
    'Data Science',
    'AI & Machine Learning',
    'Cybersecurity',
    'Languages',
    'English',
    'Arabic',
    'Spanish',
    'French',
    'Japanese',
    'Korean',
    'Cooking',
    'Baking',
    'Nutrition',
    'Arts & Crafts',
    'Drawing',
    'Painting',
    'Calligraphy',
    'Music',
    'Guitar',
    'Piano',
    'Singing',
    'Music Production',
    'Fitness & Yoga',
    'Meditation',
    'Sports',
    'Photography',
    'Video Editing',
    'Graphic Design',
    'UI/UX Design',
    'Writing',
    'Content Creation',
    'Public Speaking',
    'Business',
    'Marketing',
    'Finance',
    'Accounting',
    'Entrepreneurship',
    'Math & Science',
    'Physics',
    'Chemistry',
    'Biology',
    'Gardening',
    'DIY & Repair',
    'Other',
  ];

  static const Map<String, List<String>> _categoryKeywords = {
    'Technology': ['tech', 'software', 'hardware', 'computer', 'digital', 'it'],
    'Programming': [
      'code',
      'coding',
      'program',
      'dart',
      'python',
      'java',
      'c++',
      'flutter',
      'react',
    ],
    'Web Development': [
      'web',
      'html',
      'css',
      'javascript',
      'frontend',
      'backend',
      'fullstack',
    ],
    'Mobile Development': [
      'mobile',
      'android',
      'ios',
      'app',
      'flutter',
      'swift',
      'kotlin',
    ],
    'Data Science': [
      'data',
      'analytics',
      'statistics',
      'excel',
      'tableau',
      'sql',
    ],
    'AI & Machine Learning': [
      'ai',
      'ml',
      'machine learning',
      'deep learning',
      'neural',
      'tensorflow',
    ],
    'Cybersecurity': [
      'security',
      'hacking',
      'network',
      'firewall',
      'encryption',
    ],
    'Languages': [
      'language',
      'speak',
      'fluent',
      'translate',
      'grammar',
      'vocabulary',
    ],
    'English': ['english', 'ielts', 'toefl', 'grammar', 'writing'],
    'Arabic': ['arabic', 'quran', 'arab'],
    'Spanish': ['spanish', 'espanol'],
    'French': ['french', 'francais'],
    'Japanese': ['japanese', 'hiragana', 'katakana', 'kanji'],
    'Korean': ['korean', 'hangul', 'kpop'],
    'Cooking': ['cook', 'recipe', 'food', 'meal', 'kitchen', 'chef'],
    'Baking': ['bake', 'bread', 'cake', 'pastry', 'dessert'],
    'Nutrition': ['nutrition', 'diet', 'health', 'calories', 'meal plan'],
    'Arts & Crafts': ['art', 'craft', 'creative', 'handmade', 'sketch'],
    'Drawing': ['draw', 'sketch', 'illustration', 'pencil'],
    'Painting': ['paint', 'watercolor', 'acrylic', 'canvas'],
    'Music': ['music', 'song', 'melody', 'rhythm', 'instrument'],
    'Guitar': ['guitar', 'chord', 'strum', 'bass'],
    'Piano': ['piano', 'keyboard', 'keys', 'notes'],
    'Singing': ['sing', 'vocal', 'voice', 'choir'],
    'Fitness & Yoga': [
      'fitness',
      'yoga',
      'workout',
      'exercise',
      'gym',
      'stretch',
    ],
    'Meditation': ['meditate', 'mindfulness', 'breathing', 'calm'],
    'Sports': ['sport', 'football', 'cricket', 'basketball', 'tennis', 'swim'],
    'Photography': [
      'photo',
      'camera',
      'shoot',
      'lens',
      'portrait',
      'lightroom',
    ],
    'Video Editing': ['video', 'edit', 'premiere', 'after effects', 'youtube'],
    'Graphic Design': ['graphic', 'design', 'photoshop', 'illustrator', 'logo'],
    'UI/UX Design': [
      'ui',
      'ux',
      'figma',
      'wireframe',
      'prototype',
      'user experience',
    ],
    'Writing': ['write', 'blog', 'essay', 'story', 'copywriting', 'content'],
    'Business': ['business', 'management', 'strategy', 'leadership', 'startup'],
    'Marketing': ['marketing', 'seo', 'social media', 'ads', 'branding'],
    'Finance': ['finance', 'invest', 'stock', 'crypto', 'budget', 'money'],
    'Math & Science': [
      'math',
      'science',
      'algebra',
      'calculus',
      'physics',
      'chemistry',
    ],
    'Gardening': ['garden', 'plant', 'flower', 'soil', 'grow'],
    'DIY & Repair': ['diy', 'repair', 'fix', 'build', 'tool', 'woodwork'],
  };

  String? _validateTopic(String topic, String category) {
    if (topic.isEmpty || category == 'Other') return null;
    final keywords = _categoryKeywords[category];
    if (keywords == null) return null;
    final lower = topic.toLowerCase();
    final isRelated = keywords.any((k) => lower.contains(k));
    if (!isRelated) {
      return '"$topic" may not be related to $category. Consider using "Other" category.';
    }
    return null;
  }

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
    _wantToLearnController.dispose();
    _customCategoryController.dispose();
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
    _selectedPostType = 'Swap';
    _selectedPostCategory = 'Technology';
    _useCustomCategory = false;
    _topicWarning = null;
    _skillNameController.clear();
    _wantToLearnController.clear();
    _customCategoryController.clear();
    _descriptionController.clear();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (context, setSheetState) {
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
                child: SingleChildScrollView(
                  child: Column(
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

                      // Post type selector
                      Row(
                        children: [
                          Expanded(
                            child: ChoiceChip(
                              label: const Text('Skill Swap'),
                              selected: _selectedPostType == 'Swap',
                              onSelected: (selected) {
                                if (selected) {
                                  setSheetState(
                                    () => _selectedPostType = 'Swap',
                                  );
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
                              label: const Text('Free Teaching'),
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
                      const SizedBox(height: 4),
                      Text(
                        _selectedPostType == 'Swap'
                            ? 'You teach something, learn something in return'
                            : 'You teach freely — no exchange needed',
                        style: TextStyle(
                          color: Colors.grey.shade600,
                          fontSize: 12,
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Category dropdown
                      Row(
                        children: [
                          Expanded(
                            child: DropdownButtonFormField<String>(
                              initialValue: _useCustomCategory
                                  ? 'Other'
                                  : _selectedPostCategory,
                              decoration: const InputDecoration(
                                labelText: 'Category',
                                border: OutlineInputBorder(),
                              ),
                              isExpanded: true,
                              items: _allCategories
                                  .map(
                                    (c) => DropdownMenuItem(
                                      value: c,
                                      child: Text(c),
                                    ),
                                  )
                                  .toList(),
                              onChanged: (value) {
                                if (value != null) {
                                  setSheetState(() {
                                    _selectedPostCategory = value;
                                    _useCustomCategory = value == 'Other';
                                    _topicWarning = _validateTopic(
                                      _skillNameController.text,
                                      value,
                                    );
                                  });
                                }
                              },
                            ),
                          ),
                        ],
                      ),

                      // Custom category field (shows when Other is selected)
                      if (_useCustomCategory) ...[
                        const SizedBox(height: 12),
                        TextField(
                          controller: _customCategoryController,
                          decoration: const InputDecoration(
                            labelText: 'Enter your own category',
                            hintText: 'e.g. Robotics, Astrology...',
                            border: OutlineInputBorder(),
                          ),
                        ),
                      ],
                      const SizedBox(height: 12),

                      // What you will teach
                      TextField(
                        controller: _skillNameController,
                        decoration: InputDecoration(
                          labelText: _selectedPostType == 'Swap'
                              ? 'What you will teach'
                              : 'What you will teach (free)',
                          hintText: 'e.g. Flutter, Guitar, Dancing, Cooking...',
                          border: const OutlineInputBorder(),
                          errorText: _topicWarning,
                        ),
                        onChanged: (val) {
                          setSheetState(() {
                            _topicWarning = _validateTopic(
                              val,
                              _selectedPostCategory,
                            );
                          });
                        },
                      ),

                      // Want to learn (only for Swap)
                      if (_selectedPostType == 'Swap') ...[
                        const SizedBox(height: 12),
                        TextField(
                          controller: _wantToLearnController,
                          decoration: const InputDecoration(
                            labelText: 'What you want to learn (in exchange)',
                            hintText: 'e.g. Python, Flutter, Math, Photography...',
                            border: OutlineInputBorder(),
                          ),
                        ),
                      ],
                      const SizedBox(height: 12),

                      // Description
                      TextField(
                        controller: _descriptionController,
                        maxLines: 3,
                        decoration: const InputDecoration(
                          labelText: 'Short description (optional)',
                          border: OutlineInputBorder(),
                        ),
                      ),
                      const SizedBox(height: 20),

                      // Submit button
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF4C8E63),
                            padding: const EdgeInsets.symmetric(vertical: 14),
                          ),
                          onPressed: () async {
                            final title = _skillNameController.text.trim();
                            final wantToLearn = _wantToLearnController.text
                                .trim();
                            final finalCategory = _useCustomCategory
                                ? _customCategoryController.text
                                          .trim()
                                          .isNotEmpty
                                      ? _customCategoryController.text.trim()
                                      : 'Other'
                                : _selectedPostCategory;

                            if (title.isEmpty) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text(
                                    'Please enter what you will teach.',
                                  ),
                                ),
                              );
                              return;
                            }
                            if (_selectedPostType == 'Swap' &&
                                wantToLearn.isEmpty) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text(
                                    'Please enter what you want to learn in exchange.',
                                  ),
                                ),
                              );
                              return;
                            }

                            final desc = _descriptionController.text.trim();
                            final description = _selectedPostType == 'Swap'
                                ? '${desc.isNotEmpty ? '$desc | ' : ''}Wants to learn: $wantToLearn'
                                : desc;

                            final success = await context
                                .read<DiscoverProvider>()
                                .createSkillPost(
                                  skillName: title,
                                  category: finalCategory,
                                  description: description,
                                  postType: _selectedPostType,
                                );

                            if (!context.mounted) return;
                            Navigator.pop(sheetContext);
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  success
                                      ? 'Post published successfully!'
                                      : 'Failed to publish post. Please try again.',
                                ),
                              ),
                            );
                          },
                          child: const Text(
                            'Publish Post',
                            style: TextStyle(color: Colors.white, fontSize: 16),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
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
            selectedColor: const Color(0xFFE8F5E9),
            checkmarkColor: const Color(0xFF4C8E63),
            labelStyle: TextStyle(
              color: provider.selectedCategory == cat
                  ? const Color(0xFF4C8E63)
                  : Colors.black87,
              fontWeight: provider.selectedCategory == cat
                  ? FontWeight.bold
                  : FontWeight.normal,
            ),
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
    final skillName = (item['title'] ?? item['skill_name'] ?? 'Skill').toString();
    final userName = (user['name'] ?? item['user_name'] ?? 'User').toString();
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
                  userName.isNotEmpty ? userName[0].toUpperCase() : 'U',
                  style: const TextStyle(color: Colors.white),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      userName,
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
                child: OutlinedButton.icon(
                  onPressed: () => _handleMessage(context),
                  icon: const Icon(Icons.chat_bubble_outline, size: 16),
                  label: const Text('Message'),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: FilledButton(
                  onPressed: () => _handleRequest(context, 'Swap'),
                  style: FilledButton.styleFrom(
                    backgroundColor: const Color(0xFF4C8E63),
                  ),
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
      item['skill_name'] ?? item['title'] ?? '',
      type,
    );
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(success ? 'Request Sent!' : 'Failed')),
    );
  }

  void _handleMessage(BuildContext context) async {
    final otherUserId = item['user_id']?.toString() ?? '';
    final skillName = (item['title'] ?? item['skill_name'] ?? 'Skill').toString();
    final userName = ((item['users'] ?? {})['name'] ?? 'User').toString();

    if (otherUserId.isEmpty) return;

    final chatProvider = context.read<ChatProvider>();
    final chatId = await chatProvider.getOrCreateDirectChat(otherUserId, skillName);

    if (!context.mounted) return;
    if (chatId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Cannot message yourself')),
      );
      return;
    }

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ChatRoomScreen(chatId: chatId, userName: userName),
      ),
    );
  }
}
