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
      length: 3,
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
              Tab(text: 'Completed'),
            ],
          ),
        ),
        body: swapProvider.isLoading
            ? const Center(
                child: CircularProgressIndicator(color: Color(0xFF4C8E63)),
              )
            : Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                    child: Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(color: const Color(0xFFEFEFEF)),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: _buildSummaryTile(
                              'Pending',
                              swapProvider.pendingSwaps.length,
                              Icons.pending_actions,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _buildSummaryTile(
                              'Accepted',
                              swapProvider.acceptedSwaps.length,
                              Icons.check_circle,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _buildSummaryTile(
                              'Completed',
                              swapProvider.completedSwaps.length,
                              Icons.done_all,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  Expanded(
                    child: TabBarView(
                      children: [
                        _buildActiveList(swapProvider.acceptedSwaps),
                        _buildPendingList(
                          swapProvider.pendingSwaps,
                          swapProvider,
                        ),
                        _buildCompletedList(swapProvider.completedSwaps),
                      ],
                    ),
                  ),
                ],
              ),
      ),
    );
  }

  Widget _buildSummaryTile(String title, int count, IconData icon) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFF4F9F5),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          Icon(icon, color: const Color(0xFF4C8E63), size: 20),
          const SizedBox(width: 8),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontFamily: 'Times New Roman',
                  color: Colors.grey,
                  fontSize: 12,
                ),
              ),
              Text(
                '$count',
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  fontFamily: 'Times New Roman',
                ),
              ),
            ],
          ),
        ],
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
      padding: const EdgeInsets.all(16),
      itemCount: swaps.length,
      itemBuilder: (context, index) {
        final swap = swaps[index];
        final senderData = swap['sender'];
        final String name = senderData?['name'] ?? 'Unknown';
        final String skill = swap['skill_name'] ?? 'Not Specified';

        return Container(
          margin: const EdgeInsets.only(bottom: 12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: const Color(0xFFEFEFEF)),
          ),
          child: ListTile(
            contentPadding: const EdgeInsets.all(16),
            leading: CircleAvatar(
              backgroundColor: const Color(0xFF4C8E63),
              child: Text(
                name.isNotEmpty ? name[0] : 'U',
                style: const TextStyle(color: Colors.white),
              ),
            ),
            title: Text(
              name,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontFamily: 'Times New Roman',
              ),
            ),
            subtitle: Text(
              'Accepted swap for $skill',
              style: const TextStyle(fontFamily: 'Times New Roman'),
            ),
            trailing: const Icon(Icons.chevron_right, color: Colors.grey),
            onTap: () => _showDetailsDialog(swap),
            onLongPress: () {
              _showDetailsDialog(swap);
            },
          ),
        );
      },
    );
  }

  Widget _buildCompletedList(List<Map<String, dynamic>> swaps) {
    if (swaps.isEmpty) {
      return const Center(
        child: Text(
          'No completed swaps yet',
          style: TextStyle(fontFamily: 'Times New Roman'),
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: swaps.length,
      itemBuilder: (context, index) {
        final swap = swaps[index];
        final senderData = swap['sender'];
        final String name = senderData?['name'] ?? 'Unknown';
        final String skill = swap['skill_name'] ?? 'Not Specified';

        return Container(
          margin: const EdgeInsets.only(bottom: 12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: const Color(0xFFEFEFEF)),
          ),
          child: ListTile(
            contentPadding: const EdgeInsets.all(16),
            leading: CircleAvatar(
              backgroundColor: const Color(0xFF4C8E63),
              child: Text(
                name.isNotEmpty ? name[0] : 'U',
                style: const TextStyle(color: Colors.white),
              ),
            ),
            title: Text(
              name,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontFamily: 'Times New Roman',
              ),
            ),
            subtitle: Text(
              'Completed: $skill',
              style: const TextStyle(fontFamily: 'Times New Roman'),
            ),
            trailing: const Icon(Icons.chevron_right, color: Colors.grey),
            onTap: () => _showDetailsDialog(swap),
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
        final String skill = swap['skill_name'] ?? 'Not Specified';

        return Container(
          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: const Color(0xFFEFEFEF)),
          ),
          child: ExpansionTile(
            tilePadding: const EdgeInsets.symmetric(horizontal: 16),
            childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            leading: CircleAvatar(
              backgroundColor: const Color(0xFF4C8E63),
              child: Text(
                name.isNotEmpty ? name[0] : 'U',
                style: const TextStyle(color: Colors.white),
              ),
            ),
            title: Text(
              name,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontFamily: 'Times New Roman',
              ),
            ),
            subtitle: Text(
              'Pending request for $skill • Decide to accept or reject',
              style: const TextStyle(fontFamily: 'Times New Roman'),
            ),
            children: [
              Row(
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
                  OutlinedButton(
                    onPressed: () async {
                      if (swapId.isNotEmpty) {
                        final messenger = ScaffoldMessenger.maybeOf(context);
                        await provider.updateSwapStatus(swapId, 'Rejected');
                        if (mounted) {
                          messenger?.showSnackBar(
                            const SnackBar(
                              content: Text('Swap request rejected.'),
                            ),
                          );
                        }
                      }
                    },
                    child: const Text('Reject'),
                  ),
                  const SizedBox(width: 8),
                  ElevatedButton(
                    onPressed: () async {
                      if (swapId.isNotEmpty) {
                        final messenger = ScaffoldMessenger.maybeOf(context);
                        await provider.updateSwapStatus(swapId, 'Accepted');
                        if (mounted) {
                          messenger?.showSnackBar(
                            const SnackBar(
                              content: Text('Swap request accepted.'),
                            ),
                          );
                        }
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
            ],
          ),
        );
      },
    );
  }

  void _showDetailsDialog(Map<String, dynamic> swap) {
    final senderData = swap['sender'];
    final receiverData = swap['receiver'];
    final String status = swap['status'] ?? 'Pending';
    final String type = swap['request_type'] ?? 'Swap';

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
              'Request Type: $type',
              style: const TextStyle(fontFamily: 'Times New Roman'),
            ),
            Text(
              'Current Status: $status',
              style: const TextStyle(fontFamily: 'Times New Roman'),
            ),
          ],
        ),
        actions: [
          if (status == 'Accepted')
            TextButton(
              onPressed: () async {
                final swapId = swap['id']?.toString() ?? '';
                if (swapId.isNotEmpty) {
                  await Provider.of<SwapProvider>(
                    context,
                    listen: false,
                  ).updateSwapStatus(swapId, 'Completed');
                }
                if (context.mounted) Navigator.pop(context);
              },
              child: const Text(
                'Mark Completed',
                style: TextStyle(color: Color(0xFF4C8E63)),
              ),
            ),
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
