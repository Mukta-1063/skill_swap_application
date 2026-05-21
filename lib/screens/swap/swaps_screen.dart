import 'package:flutter/material.dart';

class SwapsScreen extends StatelessWidget {
  const SwapsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        backgroundColor: const Color(0xFFFCFAF6),
        appBar: AppBar(
          backgroundColor: const Color(0xFFFCFAF6),
          elevation: 0,
          automaticallyImplyLeading: false,
          title: const Text(
            'Swaps Board',
            style: TextStyle(
              color: Colors.black,
              fontFamily: 'Times New Roman',
              fontWeight: FontWeight.bold,
              fontSize: 24,
          ),
          bottom: const TabBar(
            indicatorColor: Color(0xFF4C8E63),
            labelColor: Color(0xFF4C8E63),
            unselectedLabelColor: Colors.grey,
            labelStyle: TextStyle(
              fontFamily: 'Times New Roman',
              fontWeight: FontWeight.bold,
              fontSize: 16,
            ),
            tabs: [
              Tab(text: 'Active'),
              Tab(text: 'Pending'),
              Tab(text: 'Completed'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            _buildSwapList('Active'),
            _buildSwapList('Pending'),
            _buildSwapList('Completed'),
          ],
        ),
      ),
    );
  }

  Widget _buildSwapList(String status) {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: 2,
      itemBuilder: (context, index) {
        return Card(
          color: Colors.white,
          elevation: 1,
          margin: const EdgeInsets.only(bottom: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
            side: BorderSide(color: Colors.grey.withOpacity(0.2), width: 1),
          ),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.between,
                  children: [
                    Text(
                      index == 0 ? 'UI/UX Design Exchange' : 'Web Development Teach',
                      style: const TextStyle(
                        fontFamily: 'Times New Roman',
                        fontWeight: FontWeight.bold,
                        fontSize: 18,
                        color: Colors.black86,
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: const Color(0xFF4C8E63).withOpacity(0.1),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        status,
                        style: const TextStyle(
                          color: Color(0xFF4C8E63),
                          fontFamily: 'Times New Roman',
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  'Partner: ${index == 0 ? "Rahat Karim" : "Anika Tahsin"}',
                  style: const TextStyle(
                    fontFamily: 'Times New Roman',
                    color: Colors.grey,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 10),
                const Divider(),
                Row(
                  mainAxisAlignment: MainAxisAlignment.between,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.star, size: 16, color: Color(0xFF4C8E63)),
                        const SizedBox(width: 4),
                        Text(
                          index == 0 ? 'Token Value: 15' : 'Token Value: 20',
                          style: const TextStyle(
                            fontFamily: 'Times New Roman',
                            fontSize: 13,
                            color: Colors.black54,
                          ),
                        ),
                      ],
                    ),
                    TextButton(
                      onPressed: () {},
                      style: TextButton.styleFrom(padding: EdgeInsets.zero),
                      child: const Text(
                        'Details',
                        style: TextStyle(
                          color: Color(0xFF4C8E63),
                          fontFamily: 'Times New Roman',
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}