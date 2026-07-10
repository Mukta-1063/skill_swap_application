import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:skill_swap_project/providers/notification_provider.dart';
import '../auth/get_started_screen.dart';
import 'edit_profile_screen.dart';
import 'location_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  double _searchRadius = 20.0;
  bool _notificationsEnabled = true;
  bool _isPrivateAccount = false;
  String _selectedTheme = "System";

  final User? currentUser = Supabase.instance.client.auth.currentUser;
  final ImagePicker _picker = ImagePicker();
  Future<Map<String, dynamic>?> _fetchUserProfile() async {
    if (currentUser == null) return null;
    try {
      final data = await Supabase.instance.client
          .from('users')
          .select()
          .eq('id', currentUser!.id)
          .maybeSingle();
      return data;
    } catch (e) {
      debugPrint("Error fetching profile: $e");
      return null;
    }
  }

  Future<List<Map<String, dynamic>>> _fetchCredentials() async {
    if (currentUser == null) return [];
    try {
      final List<dynamic> response = await Supabase.instance.client
          .from('credentials')
          .select()
          .eq('user_id', currentUser!.id);
      return List<Map<String, dynamic>>.from(response);
    } catch (e) {
      debugPrint("Error fetching credentials: $e");
      return [];
    }
  }

  void _showSnackBar(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          message,
          style: const TextStyle(fontFamily: 'Times New Roman'),
        ),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  Future<void> _uploadAndChangeProfileImage() async {
    if (currentUser == null) return;

    final messenger = ScaffoldMessenger.of(context);
    final XFile? image = await _picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 50,
    );

    if (image != null) {
      try {
        final bytes = await image.readAsBytes();
        final fileExt = image.path.split('.').last;
        final fileName = '${currentUser!.id}_profile.$fileExt';

        await Supabase.instance.client.storage
            .from('avatars')
            .uploadBinary(
              fileName,
              bytes,
              fileOptions: const FileOptions(upsert: true),
            );

        final String publicUrl = Supabase.instance.client.storage
            .from('avatars')
            .getPublicUrl(fileName);

        await Supabase.instance.client
            .from('users')
            .update({'avatar_url': publicUrl})
            .eq('id', currentUser!.id);

        setState(() {});
        messenger.showSnackBar(
          const SnackBar(
            content: Text(
              "Profile picture updated successfully!",
              style: TextStyle(fontFamily: 'Times New Roman'),
            ),
          ),
        );
      } catch (e) {
        messenger.showSnackBar(
          SnackBar(
            content: Text(
              "Upload failed: $e",
              style: const TextStyle(fontFamily: 'Times New Roman'),
            ),
          ),
        );
      }
    }
  }

  Future<void> _addCredentialDialog() async {
    if (currentUser == null) return;
    final titleController = TextEditingController();
    XFile? certificateFile;

    final messenger = ScaffoldMessenger.of(context);

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: const Text(
                "Add New Credential",
                style: TextStyle(
                  fontFamily: 'Times New Roman',
                  fontWeight: FontWeight.bold,
                ),
              ),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: titleController,
                    decoration: const InputDecoration(
                      labelText: "Certificate Title",
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.grey.shade200,
                      foregroundColor: Colors.black,
                    ),
                    onPressed: () async {
                      final file = await _picker.pickImage(
                        source: ImageSource.gallery,
                        imageQuality: 60,
                      );
                      if (file != null) {
                        setDialogState(() => certificateFile = file);
                      }
                    },
                    icon: const Icon(Icons.attach_file),
                    label: Text(
                      certificateFile == null
                          ? "Select Certificate Image"
                          : "Image Selected ✅",
                    ),
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text("Cancel"),
                ),
                TextButton(
                  onPressed: () async {
                    if (titleController.text.isNotEmpty &&
                        certificateFile != null) {
                      try {
                        final bytes = await certificateFile!.readAsBytes();
                        final fileExt = certificateFile!.path.split('.').last;
                        final uniqueName =
                            '${currentUser!.id}_cert_${DateTime.now().millisecondsSinceEpoch}.$fileExt';

                        await Supabase.instance.client.storage
                            .from('credentials')
                            .uploadBinary(uniqueName, bytes);

                        final String fileUrl = Supabase.instance.client.storage
                            .from('credentials')
                            .getPublicUrl(uniqueName);

                        await Supabase.instance.client
                            .from('credentials')
                            .insert({
                              'user_id': currentUser!.id,
                              'title': titleController.text.trim(),
                              'file_url': fileUrl,
                            });

                        if (!context.mounted) return;
                        Navigator.pop(context);
                        setState(() {});
                        messenger.showSnackBar(
                          const SnackBar(
                            content: Text(
                              "Credential added successfully!",
                              style: TextStyle(fontFamily: 'Times New Roman'),
                            ),
                          ),
                        );
                      } catch (e) {
                        messenger.showSnackBar(
                          SnackBar(
                            content: Text(
                              "Error: $e",
                              style: const TextStyle(
                                fontFamily: 'Times New Roman',
                              ),
                            ),
                          ),
                        );
                      }
                    }
                  },
                  child: const Text(
                    "Add",
                    style: TextStyle(
                      color: Color(0xFF4C8E63),
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFCFAF6),
      appBar: AppBar(
        title: const Text(
          "Profile",
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontFamily: 'Times New Roman',
            color: Color(0xFF222222),
          ),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
      ),
      body: FutureBuilder<Map<String, dynamic>?>(
        future: _fetchUserProfile(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(color: Color(0xFF4C8E63)),
            );
          }

          final userData = snapshot.data;
          final authUser = Supabase.instance.client.auth.currentUser;
          final String userName =
              userData?['name'] ??
              authUser?.userMetadata?['full_name'] ??
              authUser?.userMetadata?['name'] ??
              authUser?.email?.split('@')[0] ??
              'New Member';

          final String location = userData?['location'] ?? 'Dhaka';
          final int walletBalance = userData?['wallet_balance'] ?? 0;
          final int monthlyTokensUsed = userData?['monthly_tokens_used'] ?? 0;
          final int monthlyTokenLimit = userData?['monthly_token_limit'] ?? 100;
          final bool isPrivateAccount = userData?['is_private'] ?? false;
          final String bio =
              userData?['bio'] ?? 'Hey there! I am ready to swap skills.';
          _searchRadius = (userData?['search_radius'] ?? 20.0).toDouble();
          _isPrivateAccount = isPrivateAccount;

          final String? avatarUrl =
              userData?['avatar_url'] ?? authUser?.userMetadata?['avatar_url'];

          final int swapsCount = userData?['swaps_count'] ?? 0;
          final double rating = (userData?['rating'] ?? 0.0).toDouble();
          final int reviewsCount = userData?['reviews_count'] ?? 0;
          return SafeArea(
            child: SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 24.0,
                  vertical: 16.0,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    GestureDetector(
                      onTap: _uploadAndChangeProfileImage,
                      child: CircleAvatar(
                        radius: 50,
                        backgroundColor: const Color(0xFF81C784),
                        backgroundImage: avatarUrl != null
                            ? NetworkImage(avatarUrl)
                            : null,
                        child: avatarUrl == null
                            ? Text(
                                userName.isNotEmpty
                                    ? userName[0].toUpperCase()
                                    : 'M',
                                style: const TextStyle(
                                  fontSize: 40,
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                ),
                              )
                            : null,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      userName,
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        fontFamily: 'Times New Roman',
                      ),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(
                          Icons.location_on_outlined,
                          size: 16,
                          color: Colors.grey,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          location,
                          style: const TextStyle(
                            color: Colors.grey,
                            fontFamily: 'Times New Roman',
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      bio,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Colors.grey.shade700,
                        fontFamily: 'Times New Roman',
                      ),
                    ),
                    const SizedBox(height: 20),

                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        _buildStatItem("$swapsCount", "Swaps"),
                        _buildStatItem(
                          "$rating",
                          "$reviewsCount reviews",
                          isRating: true,
                        ),
                        _buildStatItem(
                          "$walletBalance",
                          "Tokens",
                          isToken: true,
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),

                    InkWell(
                      onTap: () => _showWalletBottomSheet(
                        context,
                        walletBalance,
                        monthlyTokensUsed,
                        monthlyTokenLimit,
                      ),
                      borderRadius: BorderRadius.circular(24),
                      child: Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: const Color(0xFFE8F5E9),
                          borderRadius: BorderRadius.circular(24),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Row(
                              children: [
                                const CircleAvatar(
                                  backgroundColor: Colors.white,
                                  child: Icon(
                                    Icons.bolt,
                                    color: Color(0xFF4C8E63),
                                  ),
                                ),
                                const SizedBox(width: 16),
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      "$walletBalance Tokens",
                                      style: const TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.bold,
                                        color: Color(0xFF4C8E63),
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    const Text(
                                      "Tap to manage your wallet",
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: Colors.grey,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                            const CircleAvatar(
                              backgroundColor: Color(0xFF4C8E63),
                              radius: 16,
                              child: Icon(
                                Icons.arrow_forward,
                                color: Colors.white,
                                size: 16,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),

                    const SizedBox(height: 24),

                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          "CREDENTIALS",
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: Colors.grey.shade600,
                            letterSpacing: 1.2,
                            fontFamily: 'Times New Roman',
                          ),
                        ),
                        TextButton.icon(
                          onPressed: _addCredentialDialog,
                          style: TextButton.styleFrom(
                            backgroundColor: const Color(0xFFE8F5E9),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                          ),
                          icon: const Icon(
                            Icons.add,
                            color: Color(0xFF4C8E63),
                            size: 16,
                          ),
                          label: const Text(
                            "Add",
                            style: TextStyle(
                              color: Color(0xFF4C8E63),
                              fontWeight: FontWeight.bold,
                              fontFamily: 'Times New Roman',
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),

                    FutureBuilder<List<Map<String, dynamic>>>(
                      future: _fetchCredentials(),
                      builder: (context, credSnapshot) {
                        if (credSnapshot.connectionState ==
                            ConnectionState.waiting) {
                          return const LinearProgressIndicator(
                            color: Color(0xFF4C8E63),
                          );
                        }
                        final creds = credSnapshot.data ?? [];
                        if (creds.isEmpty) {
                          return const Padding(
                            padding: EdgeInsets.symmetric(vertical: 12.0),
                            child: Text(
                              "No credentials added yet",
                              style: TextStyle(
                                color: Colors.grey,
                                fontSize: 14,
                                fontFamily: 'Times New Roman',
                              ),
                            ),
                          );
                        }
                        return ListView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: creds.length,
                          itemBuilder: (context, index) {
                            final item = creds[index];
                            return Card(
                              color: Colors.white,
                              elevation: 0,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                                side: BorderSide(color: Colors.grey.shade200),
                              ),
                              child: ListTile(
                                leading: const Icon(
                                  Icons.verified,
                                  color: Color(0xFF4C8E63),
                                ),
                                title: Text(
                                  item['title'] ?? 'Certificate',
                                  style: const TextStyle(
                                    fontFamily: 'Times New Roman',
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                trailing: const Icon(
                                  Icons.visibility_outlined,
                                  size: 20,
                                ),
                                onTap: () =>
                                    _showSnackBar("Opening certificate..."),
                              ),
                            );
                          },
                        );
                      },
                    ),
                    const SizedBox(height: 24),

                    _buildSectionTitle("ACCOUNT"),
                    _buildListTile(
                      Icons.person_outline,
                      "Edit Profile",
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const EditProfileScreen(),
                          ),
                        ).then((_) {
                          if (mounted) setState(() {});
                        });
                      },
                    ),
                    _buildListTile(
                      Icons.location_on_outlined,
                      "Location",
                      trailingText: location,
                      onTap: () async {
                        final result = await Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const LocationScreen(),
                          ),
                        );
                        if (result != null && mounted) {
                          setState(() {});
                        }
                      },
                    ),
                    _buildListTile(
                      Icons.account_balance_wallet_outlined,
                      "Wallet",
                      trailingText: "Manage tokens",
                      onTap: () => _showWalletBottomSheet(
                        context,
                        walletBalance,
                        monthlyTokensUsed,
                        monthlyTokenLimit,
                      ),
                    ),
                    _buildListTile(
                      Icons.logout,
                      "Logout",
                      trailingText: "Sign out",
                      onTap: _handleLogout,
                    ),
                    const SizedBox(height: 16),

                    _buildSectionTitle("PREFERENCES"),
                    _buildListTile(
                      Icons.track_changes,
                      "Search Radius",
                      trailingText: "${_searchRadius.toInt()}km",
                      onTap: () => _showSearchRadiusDialog(),
                    ),
                    _buildListTile(
                      Icons.notifications_none,
                      'Notifications',
                      trailingText: _notificationsEnabled ? 'On' : 'Off',
                      onTap: () {
                        setState(() => _notificationsEnabled = !_notificationsEnabled);
                        context.read<NotificationProvider>().toggleNotifications(_notificationsEnabled);
                      },
                    ),
                    _buildListTile(
                      Icons.lock_outline,
                      "Privacy",
                      trailingText: _isPrivateAccount ? "Private" : "Public",
                      onTap: () => _showPrivacyDialog(),
                    ),
                    _buildListTile(
                      Icons.dark_mode_outlined,
                      "Appearance",
                      trailingText: _selectedTheme,
                      onTap: () => _showAppearanceDialog(),
                    ),
                    const SizedBox(height: 40),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildStatItem(
    String val,
    String label, {
    bool isRating = false,
    bool isToken = false,
  }) {
    return Column(
      children: [
        Row(
          children: [
            if (isRating)
              const Icon(Icons.star, color: Colors.orange, size: 20),
            if (isToken)
              const Icon(Icons.bolt, color: Color(0xFF4C8E63), size: 20),
            const SizedBox(width: 4),
            Text(
              val,
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Color(0xFF222222),
                fontFamily: 'Times New Roman',
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: const TextStyle(
            fontSize: 13,
            color: Colors.grey,
            fontFamily: 'Times New Roman',
          ),
        ),
      ],
    );
  }

  Widget _buildSectionTitle(String title) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12.0),
        child: Text(
          title,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.bold,
            color: Colors.grey.shade600,
            letterSpacing: 1.2,
            fontFamily: 'Times New Roman',
          ),
        ),
      ),
    );
  }

  Widget _buildListTile(
    IconData leadIcon,
    String title, {
    String? trailingText,
    Color? trailingColor,
    VoidCallback? onTap,
  }) {
    return ListTile(
      tileColor: Colors.white,
      contentPadding: EdgeInsets.zero,
      leading: Icon(leadIcon, color: const Color(0xFF333333), size: 24),
      title: Text(
        title,
        style: const TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w500,
          color: Color(0xFF222222),
          fontFamily: 'Times New Roman',
        ),
      ),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (trailingText != null)
            Text(
              trailingText,
              style: TextStyle(
                fontSize: 14,
                color: trailingColor ?? Colors.grey.shade500,
                fontFamily: 'Times New Roman',
              ),
            ),
          const SizedBox(width: 4),
          Icon(Icons.arrow_forward_ios, size: 14, color: Colors.grey.shade400),
        ],
      ),
      onTap: onTap,
    );
  }

  void _showWalletBottomSheet(
    BuildContext context,
    int balance,
    int monthlyUsed,
    int monthlyLimit,
  ) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            int currentBalance = balance;
            int currentMonthlyUsed = monthlyUsed;
            const int lessonCost = 10;

            return Container(
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
              ),
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: Colors.grey[300],
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                  const SizedBox(height: 20),
                  const Text(
                    "My Skill Wallet 🪙",
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      fontFamily: 'Times New Roman',
                    ),
                  ),
                  const SizedBox(height: 24),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(vertical: 20),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF4F9F5),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Column(
                      children: [
                        const Text(
                          "Available Balance",
                          style: TextStyle(fontSize: 14, color: Colors.grey),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          "$currentBalance Tokens",
                          style: const TextStyle(
                            fontSize: 32,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF4C8E63),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          "Monthly limit: $monthlyLimit • Used: $currentMonthlyUsed",
                          style: const TextStyle(
                            fontSize: 12,
                            color: Colors.grey,
                            fontFamily: 'Times New Roman',
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () async {
                            await Supabase.instance.client
                                .from('users')
                                .update({'wallet_balance': currentBalance + 50})
                                .eq('id', currentUser!.id);
                            setModalState(() => currentBalance += 50);
                            if (mounted) setState(() {});
                          },
                          child: const Text('Add 50 Tokens'),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: ElevatedButton(
                          onPressed: () async {
                            if (currentBalance >= lessonCost &&
                                currentMonthlyUsed < monthlyLimit) {
                              await Supabase.instance.client
                                  .from('users')
                                  .update({
                                    'wallet_balance':
                                        currentBalance - lessonCost,
                                    'monthly_tokens_used':
                                        currentMonthlyUsed + lessonCost,
                                  })
                                  .eq('id', currentUser!.id);
                              setModalState(() {
                                currentBalance -= lessonCost;
                                currentMonthlyUsed += lessonCost;
                              });
                              if (mounted) setState(() {});
                            }
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF4C8E63),
                          ),
                          child: const Text('Book Lesson (10)'),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Future<void> _handleLogout() async {
    try {
      await Supabase.instance.client.auth.signOut();
      if (!mounted) return;
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (context) => const GetStartedScreen()),
        (route) => false,
      );
    } catch (e) {
      if (mounted) {
        _showSnackBar('Logout failed: $e');
      }
    }
  }

  void _showPrivacyDialog() {
    showDialog(
      context: context,
      builder: (context) {
        final navigator = Navigator.of(context);

        return AlertDialog(
          title: const Text(
            "Privacy Settings",
            style: TextStyle(
              fontFamily: 'Times New Roman',
              fontWeight: FontWeight.bold,
            ),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text("Private Account"),
                value: _isPrivateAccount,
                onChanged: (value) async {
                  await Supabase.instance.client
                      .from('users')
                      .update({'is_private': value})
                      .eq('id', currentUser!.id);
                  if (mounted) {
                    setState(() => _isPrivateAccount = value);
                    navigator.pop();
                  }
                },
              ),
              const SizedBox(height: 8),
              const Text(
                "Only approved people can see your profile and request swaps.",
                style: TextStyle(
                  fontFamily: 'Times New Roman',
                  color: Colors.grey,
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  void _showSearchRadiusDialog() {
    showDialog(
      context: context,
      builder: (context) {
        final navigator = Navigator.of(context);

        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: const Text(
                "Search Radius",
                style: TextStyle(
                  fontFamily: 'Times New Roman',
                  fontWeight: FontWeight.bold,
                ),
              ),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text("Find swappers within ${_searchRadius.toInt()} km"),
                  Slider(
                    value: _searchRadius,
                    min: 5,
                    max: 100,
                    divisions: 19,
                    activeColor: const Color(0xFF4C8E63),
                    onChanged: (value) {
                      setDialogState(() => _searchRadius = value);
                      setState(() => _searchRadius = value);
                    },
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    "Your current location is shown from your saved profile place.",
                    style: TextStyle(
                      fontFamily: 'Times New Roman',
                      color: Colors.grey,
                    ),
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () async {
                    await Supabase.instance.client
                        .from('users')
                        .update({'search_radius': _searchRadius})
                        .eq('id', currentUser!.id);
                    if (mounted) {
                      navigator.pop();
                    }
                  },
                  child: const Text(
                    "Done",
                    style: TextStyle(
                      color: Color(0xFF4C8E63),
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }

  void _showAppearanceDialog() {
    final notifProvider = context.read<NotificationProvider>();
    String current = 'System';
    if (notifProvider.themeMode == ThemeMode.light) current = 'Light Mode';
    if (notifProvider.themeMode == ThemeMode.dark) current = 'Dark Mode';

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text(
            'Appearance',
            style: TextStyle(
              fontFamily: 'Times New Roman',
              fontWeight: FontWeight.bold,
            ),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: ['Light Mode', 'Dark Mode', 'System'].map((theme) {
              final isSelected = current == theme;
              return InkWell(
                onTap: () {
                  notifProvider.setThemeMode(theme);
                  setState(() => _selectedTheme = theme);
                  Navigator.pop(context);
                },
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 12.0, horizontal: 8.0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        theme,
                        style: const TextStyle(
                          fontFamily: 'Times New Roman',
                          fontSize: 16,
                        ),
                      ),
                      Icon(
                        isSelected ? Icons.radio_button_checked : Icons.radio_button_off,
                        color: isSelected ? const Color(0xFF4C8E63) : Colors.grey,
                      ),
                    ],
                  ),
                ),
              );
            }).toList(),
          ),
        );
      },
    );
  }
}
