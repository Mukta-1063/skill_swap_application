import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/swap_provider.dart';

class SwapsScreen extends StatefulWidget {
  const SwapsScreen({super.key});

  @override
  State<SwapsScreen> createState() => _SwapsScreenState();
}

class _SwapsScreenState extends State<SwapsScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<SwapProvider>(context, listen: false).fetchSwaps();
    });
  }

  @override
  Widget build(BuildContext context) {
    final swapProvider = Provider.of<SwapProvider>(context);

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        backgroundColor: const Color(0xFFFCFAF6),
        appBar: AppBar(
          backgroundColor: const Color(0xFFFCFAF6),
          elevation: 0,
          title: const Text(
            'Skill Swap Requests',
            style: TextStyle(
              fontFamily: 'Times New Roman',
              fontWeight: FontWeight.bold,
              color: Colors.black,
            ),
          ),
          bottom: const TabBar(
            labelColor: Color(0xFF4C8E63),
            unselectedLabelColor: Colors.grey,
            indicatorColor: Color(0xFF4C8E63),
            tabs: [
              Tab(text: 'Active (Accepted)'),
              Tab(text: 'Pending'),
            ],
          ),
        ),
        body: swapProvider.isLoading
            ? const Center(
                child: CircularProgressIndicator(color: Color(0xFF4C8E63)),
              )
            : TabBarView(
                children: [
                  _buildActiveList(swapProvider.acceptedSwaps),
                  _buildPendingList(swapProvider.pendingSwaps, swapProvider),
                ],
              ),
      ),
    );
  }

  Widget _buildActiveList(List<Map<String, dynamic>> swaps) {
    if (swaps.isEmpty) {
      return const Center(
        child: Text(
          'No active swaps',
          style: TextStyle(fontFamily: 'Times New Roman'),
        ),
      );
    }

    return ListView.builder(
      itemCount: swaps.length,
      itemBuilder: (context, index) {
        final swap = swaps[index];
        final senderData = swap['sender'];
        final String name = senderData?['name'] ?? 'Unknown';

        return Card(
          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          color: Colors.white,
          elevation: 1,
          child: ListTile(
            title: Text(
              name,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontFamily: 'Times New Roman',
              ),
            ),
            subtitle: Text(
              'Skill: ${swap['skill_name'] ?? 'Not Specified'}',
              style: const TextStyle(fontFamily: 'Times New Roman'),
            ),
            trailing: const Icon(Icons.chat, color: Color(0xFF4C8E63)),
            onTap: () {
              _openChatScreen(swap);
            },
            onLongPress: () {
              _showDetailsDialog(swap);
            },
          ),
        );
      },
    );
  }

  Widget _buildPendingList(
    List<Map<String, dynamic>> swaps,
    SwapProvider provider,
  ) {
    if (swaps.isEmpty) {
      return const Center(
        child: Text(
          'No pending requests',
          style: TextStyle(fontFamily: 'Times New Roman'),
        ),
      );
    }

    return ListView.builder(
      itemCount: swaps.length,
      itemBuilder: (context, index) {
        final swap = swaps[index];
        final senderData = swap['sender'];
        final String name = senderData?['name'] ?? 'Unknown';
        final String swapId = swap['id']?.toString() ?? '';

        return Card(
          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          color: Colors.white,
          elevation: 1,
          child: ExpansionTile(
            title: Text(
              name,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontFamily: 'Times New Roman',
              ),
            ),
            subtitle: const Text(
              'Status: Pending',
              style: TextStyle(fontFamily: 'Times New Roman'),
            ),
            children: [
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    TextButton(
                      onPressed: () => _showDetailsDialog(swap),
                      child: const Text(
                        'Details',
                        style: TextStyle(color: Colors.grey),
                      ),
                    ),
                    const SizedBox(width: 8),
                    ElevatedButton(
                      onPressed: () async {
                        if (swapId.isNotEmpty) {
                          await provider.updateSwapStatus(swapId, 'Rejected');
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.red.shade400,
                      ),
                      child: const Text(
                        'Reject',
                        style: TextStyle(color: Colors.white),
                      ),
                    ),
                    const SizedBox(width: 8),
                    ElevatedButton(
                      onPressed: () async {
                        if (swapId.isNotEmpty) {
                          await provider.updateSwapStatus(swapId, 'Accepted');
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF4C8E63),
                      ),
                      child: const Text(
                        'Accept',
                        style: TextStyle(color: Colors.white),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  void _openChatScreen(Map<String, dynamic> swap) {
    final senderData = swap['sender'];
    final String name = senderData?['name'] ?? 'User';
    final String swapId = swap['id']?.toString() ?? '';

    debugPrint("Opening chat for swapId: $swapId with $name");
  }

  void _showDetailsDialog(Map<String, dynamic> swap) {
    final senderData = swap['sender'];
    final receiverData = swap['receiver'];

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text(
          'Swap Information Details',
          style: TextStyle(
            fontFamily: 'Times New Roman',
            fontWeight: FontWeight.bold,
          ),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Sender: ${senderData?['name'] ?? 'Unknown'}',
              style: const TextStyle(fontFamily: 'Times New Roman'),
            ),
            Text(
              'Sender Email: ${senderData?['email'] ?? 'N/A'}',
              style: const TextStyle(fontFamily: 'Times New Roman'),
            ),
            Text(
              'Location: ${senderData?['location'] ?? 'N/A'}',
              style: const TextStyle(fontFamily: 'Times New Roman'),
            ),
            const Divider(),
            Text(
              'Receiver: ${receiverData?['name'] ?? 'Unknown'}',
              style: const TextStyle(fontFamily: 'Times New Roman'),
            ),
            Text(
              'Requested Skill: ${swap['skill_name'] ?? 'N/A'}',
              style: const TextStyle(fontFamily: 'Times New Roman'),
            ),
            Text(
              'Current Status: ${swap['status'] ?? 'Pending'}',
              style: const TextStyle(fontFamily: 'Times New Roman'),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text(
              'Close',
              style: TextStyle(color: Color(0xFF4C8E63)),
            ),
          ),
        ],
      ),
    );
  }
}
