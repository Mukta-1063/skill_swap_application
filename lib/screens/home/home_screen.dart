import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:skill_swap_project/providers/auth_provider.dart';
import '../../providers/discover_provider.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  bool _showInstructors = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<DiscoverProvider>(
        context,
        listen: false,
      ).fetchDiscoverSkills();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFCFAF6),
      appBar: AppBar(
        backgroundColor: const Color(0xFFFCFAF6),
        elevation: 0,
        automaticallyImplyLeading: false,
        title: const Text(
          "Discover Skills",
          style: TextStyle(
            color: Color(0xFF222222),
            fontWeight: FontWeight.bold,
            fontSize: 24,
            fontFamily: 'Times New Roman',
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.tune, color: Color(0xFF4C8E63)),
            onPressed: () {},
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16.0),
        child: Column(
          children: [
            const SizedBox(height: 12),
            Row(
              children: [
                GestureDetector(
                  onTap: () => setState(() => _showInstructors = true),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: _showInstructors
                          ? const Color(0xFF4C8E63)
                          : Colors.transparent,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: _showInstructors
                            ? const Color(0xFF4C8E63)
                            : Colors.grey.shade300,
                      ),
                    ),
                    child: Text(
                      "Available Instructors",
                      style: TextStyle(
                        fontFamily: 'Times New Roman',
                        fontWeight: FontWeight.bold,
                        color: _showInstructors
                            ? Colors.white
                            : Colors.grey.shade600,
                        fontSize: 13,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                GestureDetector(
                  onTap: () => setState(() => _showInstructors = false),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: !_showInstructors
                          ? const Color(0xFF4C8E63)
                          : Colors.transparent,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: !_showInstructors
                            ? const Color(0xFF4C8E63)
                            : Colors.grey.shade300,
                      ),
                    ),
                    child: Text(
                      "Self Learners",
                      style: TextStyle(
                        fontFamily: 'Times New Roman',
                        fontWeight: FontWeight.bold,
                        color: !_showInstructors
                            ? Colors.white
                            : Colors.grey.shade600,
                        fontSize: 13,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Expanded(
              child: Consumer<DiscoverProvider>(
                builder: (context, provider, child) {
                  if (provider.isLoading) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  if (provider.skills.isEmpty) {
                    return const Center(
                      child: Text(
                        'No skills found in database.',
                        style: TextStyle(
                          fontFamily: 'Times New Roman',
                          fontSize: 16,
                        ),
                      ),
                    );
                  }

                  return ListView.builder(
                    itemCount: provider.skills.length,
                    itemBuilder: (context, index) {
                      final skill = provider.skills[index];

                      final skillId = skill['id']?.toString() ?? '';
                      final title =
                          skill['title']?.toString() ?? 'No Skill Title';
                      final receiverId = skill['user_id']?.toString() ?? '';
                      final location =
                          skill['location']?.toString() ?? 'Unknown Location';

                      final user = skill['users'] as Map<String, dynamic>?;
                      final userName =
                          user?['name']?.toString() ?? 'Unknown User';
                      final initial = userName.isNotEmpty
                          ? userName[0].toUpperCase()
                          : 'S';

                      return _buildDiscoverCard(
                        context,
                        provider,
                        userName,
                        location,
                        title,
                        title,
                        initial,
                        _showInstructors,
                        receiverId,
                        skillId,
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

  Widget _buildDiscoverCard(
    BuildContext context,
    DiscoverProvider provider,
    String name,
    String location,
    String teach,
    String learn,
    String initial,
    bool isInstructor,
    String receiverId,
    String skillId,
  ) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 8),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: const Color(0xFFEFEFEF)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 24,
                backgroundColor: const Color(0xFF7CB686),
                child: Text(
                  initial,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontFamily: 'Times New Roman',
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    name,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      fontFamily: 'Times New Roman',
                    ),
                  ),
                  const SizedBox(height: 2),
                  Row(
                    children: [
                      const Icon(
                        Icons.location_on_outlined,
                        color: Colors.grey,
                        size: 14,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        location,
                        style: const TextStyle(
                          color: Colors.grey,
                          fontSize: 13,
                          fontFamily: 'Times New Roman',
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              if (isInstructor) ...[
                _buildSkillBadge(
                  "Teaches: $teach",
                  const Color(0xFFE8F5E9),
                  const Color(0xFF4C8E63),
                ),
                const SizedBox(width: 8),
                _buildSkillBadge(
                  "Wants: $learn",
                  const Color(0xFFFFF8E1),
                  Colors.orange.shade800,
                ),
              ] else ...[
                _buildSkillBadge(
                  "Wants to Learn: $learn",
                  const Color(0xFFE3F2FD),
                  Colors.blue.shade800,
                ),
                const SizedBox(width: 8),
                _buildSkillBadge(
                  "Free Learning",
                  const Color(0xFFF3E5F5),
                  Colors.purple.shade700,
                ),
              ],
            ],
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            height: 44,
            child: ElevatedButton(
              onPressed: () async {
                final currentUser = Provider.of<AuthProvider>(
                  context,
                  listen: false,
                ).currentUser;
                final userId = currentUser?.id;
                if (userId == null) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Please log in first!')),
                  );
                  return;
                }

                bool success = false;
                if (isInstructor) {
                  success = await provider.sendSwapRequestFromDiscover(
                    receiverId,
                    skillId,
                    senderId: userId,
                  );
                } else {
                  success = await provider.sendHelpRequestFromDiscover(
                    receiverId,
                    learn,
                    senderId: userId,
                  );
                }

                if (success && context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        isInstructor
                            ? 'Connect request sent successfully!'
                            : 'Help request sent successfully!',
                        style: const TextStyle(fontFamily: 'Times New Roman'),
                      ),
                    ),
                  );
                } else if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text(
                        'Failed to send request. Check your internet/database.',
                      ),
                    ),
                  );
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF4C8E63),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(24),
                ),
                elevation: 0,
              ),
              child: Text(
                isInstructor ? "Connect to Swap" : "Offer to Help",
                style: const TextStyle(
                  fontFamily: 'Times New Roman',
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSkillBadge(String text, Color bg, Color textCol) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        text,
        style: TextStyle(
          color: textCol,
          fontSize: 12,
          fontWeight: FontWeight.bold,
          fontFamily: 'Times New Roman',
        ),
      ),
    );
  }
}
