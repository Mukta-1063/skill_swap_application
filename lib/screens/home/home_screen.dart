import 'package:flutter/material.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  bool _showInstructors = true;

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
              child: ListView(
                children: _showInstructors
                    ? _buildInstructorList()
                    : _buildLearnerList(),
              ),
            ),
          ],
        ),
      ),
    );
  }

  List<Widget> _buildInstructorList() {
    return [
      _buildDiscoverCard(
        "Shamiul Alim",
        "Uttara, Dhaka",
        "Web Development",
        "Flutter",
        "A",
        true,
      ),
      _buildDiscoverCard(
        "Raisul Islam",
        "Banani, Dhaka",
        "English Speaking",
        "Math",
        "S",
        true,
      ),
      _buildDiscoverCard(
        "R.K Mukta",
        "Kishoreganj, Dhaka",
        "Python AI",
        "Video Editing",
        "J",
        true,
      ),
    ];
  }

  List<Widget> _buildLearnerList() {
    return [
      _buildDiscoverCard(
        "Mukta",
        "Uttara, Dhaka",
        "",
        "Data Structure & Algorithm",
        "M",
        false,
      ),
      _buildDiscoverCard(
        "Raisul Islam",
        "Kalpar, Dhaka",
        "",
        "Digital Marketing",
        "R",
        false,
      ),
      _buildDiscoverCard(
        "Mika",
        "Police bari, Dhaka",
        "",
        "Guitar Lessons",
        "M",
        false,
      ),
      _buildDiscoverCard(
        "Turjoy",
        "uttara, Dhaka",
        "",
        "mobile app development",
        "T",
        false,
      ),
    ];
  }

  Widget _buildDiscoverCard(
    String name,
    String location,
    String teach,
    String learn,
    String initial,
    bool isInstructor,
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
              onPressed: () {},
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
