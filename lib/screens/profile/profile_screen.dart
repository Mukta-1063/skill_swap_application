import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:skill_swap_project/providers/profile_provider.dart';
import 'edit_profile_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  bool _availableForSwaps = true;

  @override
  void initState() {
    super.initState();
    // স্ক্রিনটি ওপেন হওয়ার সাথে সাথে ডাটাবেজ থেকে কারেন্ট ইউজারের প্রোফাইল লোড করা
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<ProfileProvider>(context, listen: false).loadUserProfile();
    });
  }

  void _showSnackBar(String message) {
    if (!mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 2),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final profileProvider = Provider.of<ProfileProvider>(context);
    final profile = profileProvider.profileData;

    return Scaffold(
      backgroundColor: const Color(0xFFFCFAF6),
      appBar: AppBar(
        backgroundColor: const Color(0xFFFCFAF6),
        elevation: 0,
        centerTitle: true,
        title: const Text(
          "Profile",
          style: TextStyle(
            color: Color(0xFF222222),
            fontWeight: FontWeight.bold,
            fontSize: 24,
            fontFamily: 'Times New Roman',
          ),
        ),
      ),
      // ডাটাবেজ থেকে ডেটা লোড হওয়ার সময় একটি সুন্দর প্রোগ্রেস বার দেখানো
      body: profileProvider.isLoading
          ? const Center(
              child: CircularProgressIndicator(color: Color(0xFF4C8E63)),
            )
          : SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                child: Column(
                  children: [
                    const SizedBox(height: 16),
                    Stack(
                      children: [
                        Container(
                          width: 120,
                          height: 120,
                          decoration: const BoxDecoration(
                            color: Color(0xFF7CB686),
                            shape: BoxShape.circle,
                          ),
                          child: Center(
                            child: Text(
                              profile?.name.isNotEmpty == true
                                  ? profile!.name[0].toUpperCase()
                                  : 'P',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 54,
                                fontWeight: FontWeight.bold,
                                fontFamily: 'Times New Roman',
                              ),
                            ),
                          ),
                        ),
                        Positioned(
                          bottom: 4,
                          right: 4,
                          child: Container(
                            padding: const EdgeInsets.all(2),
                            decoration: const BoxDecoration(
                              color: Colors.white,
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.check_circle,
                              color: Color(0xFF4C8E63),
                              size: 26,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Text(
                      profile?.name.isNotEmpty == true
                          ? profile!.name
                          : 'Skill Swap User',
                      style: const TextStyle(
                        fontSize: 26,
                        fontWeight: FontWeight.bold,
                        color: Color.fromARGB(255, 116, 105, 105),
                        fontFamily: 'Times New Roman',
                      ),
                    ),
                    const SizedBox(height: 6),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(
                          Icons.location_on_outlined,
                          color: Colors.grey,
                          size: 18,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          profile?.location.isNotEmpty == true
                              ? profile!.location
                              : 'Dhaka, Bangladesh',
                          style: const TextStyle(
                            fontSize: 16,
                            color: Colors.grey,
                            fontFamily: 'Times New Roman',
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16.0),
                      child: Text(
                        profile?.bio.isNotEmpty == true
                            ? profile!.bio
                            : profile != null &&
                                  (profile.teachesSkill.isNotEmpty ||
                                      profile.learnsSkill.isNotEmpty)
                            ? '${profile.name} teaches ${profile.teachesSkill.isNotEmpty ? profile.teachesSkill : 'Skills'} and wants to learn ${profile.learnsSkill.isNotEmpty ? profile.learnsSkill : 'Skills'}.'
                            : 'Welcome to Skill Swap! Go to Edit Profile to add your skills and bio.',
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 15,
                          color: Color(0xFF555555),
                          fontFamily: 'Times New Roman',
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        _buildStatItem(
                          profile?.successfulSwaps.toString() ?? '0',
                          "Swaps",
                        ),
                        Container(
                          height: 30,
                          width: 1,
                          color: Colors.grey.shade300,
                        ),
                        _buildStatItem("4.9", "12 reviews", isRating: true),
                        Container(
                          height: 30,
                          width: 1,
                          color: Colors.grey.shade300,
                        ),
                        _buildStatItem(
                          profile?.tokens.toStringAsFixed(2) ?? '0.00',
                          "Tokens",
                          isToken: true,
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),
                    InkWell(
                      onTap: () =>
                          _showSnackBar('Wallet management is coming soon.'),
                      borderRadius: BorderRadius.circular(24),
                      child: Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: const Color(0xFFE8F5E9),
                          borderRadius: BorderRadius.circular(24),
                          border: Border.all(
                            color: Colors.green.withValues(alpha: 0.1),
                          ),
                        ),
                        child: Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(10),
                              decoration: const BoxDecoration(
                                color: Color(0xFFC8E6C9),
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Icons.bolt,
                                color: Color(0xFF4C8E63),
                                size: 24,
                              ),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    profile != null
                                        ? '${profile.tokens.toStringAsFixed(2)} Tokens'
                                        : '0.00 Tokens',
                                    style: const TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                      color: Color(0xFF4C8E63),
                                      fontFamily: 'Times New Roman',
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  const Text(
                                    "Tap to manage your wallet",
                                    style: TextStyle(
                                      fontSize: 13,
                                      color: Colors.grey,
                                      fontFamily: 'Times New Roman',
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.all(8),
                              decoration: const BoxDecoration(
                                color: Color(0xFF4C8E63),
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Icons.arrow_forward,
                                color: Colors.white,
                                size: 18,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFE8F5E9),
                        borderRadius: BorderRadius.circular(24),
                        border: Border.all(
                          color: Colors.green.withValues(alpha: 0.2),
                        ),
                      ),
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(8),
                            decoration: const BoxDecoration(
                              color: Color(0xFFC8E6C9),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.check_circle_outline,
                              color: Color(0xFF4C8E63),
                            ),
                          ),
                          const SizedBox(width: 12),
                          const Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  "Available for Swaps",
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                    fontFamily: 'Times New Roman',
                                  ),
                                ),
                                Text(
                                  "Your offers are visible to neighbors",
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: Colors.grey,
                                    fontFamily: 'Times New Roman',
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Switch(
                            value: _availableForSwaps,
                            activeThumbColor: Colors.white,
                            activeTrackColor: const Color(0xFF4C8E63),
                            onChanged: (value) {
                              setState(() {
                                _availableForSwaps = value;
                              });
                            },
                          ),
                        ],
                      ),
                    ),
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
                          onPressed: () => _showSnackBar(
                            'Add credentials feature will be available soon.',
                          ),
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
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFF8E1),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: Colors.orange.shade200),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(
                            Icons.warning_amber_rounded,
                            color: Colors.orange.shade700,
                            size: 24,
                          ),
                          const SizedBox(width: 12),
                          const Expanded(
                            child: Text(
                              "Skill Swap does not verify credentials. Users are responsible for verifying credentials independently before any swap.",
                              style: TextStyle(
                                fontSize: 13,
                                color: Color(0xFF555555),
                                height: 1.4,
                                fontFamily: 'Times New Roman',
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),
                    const Text(
                      "No credentials added yet",
                      style: TextStyle(
                        color: Colors.grey,
                        fontSize: 15,
                        fontFamily: 'Times New Roman',
                      ),
                    ),
                    const SizedBox(height: 24),
                    _buildSectionTitle("ACCOUNT"),
                    _buildListTile(
                      Icons.person_outline,
                      "Edit Profile",
                      trailingIcon: Icons.arrow_forward_ios,
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const EditProfileScreen(),
                          ),
                        );
                      },
                    ),
                    _buildListTile(
                      Icons.location_on_outlined,
                      "Location",
                      trailingText: profile?.location.isNotEmpty == true
                          ? profile!.location
                          : 'Dhaka',
                      onTap: () => _showSnackBar(
                        'Current location: ${profile?.location.isNotEmpty == true ? profile!.location : 'Dhaka'}',
                      ),
                    ),
                    _buildListTile(
                      Icons.verified_user_outlined,
                      "Verification",
                      trailingText: "Verified",
                      trailingColor: const Color(0xFF4C8E63),
                      onTap: () =>
                          _showSnackBar('Your account is currently verified.'),
                    ),
                    _buildListTile(
                      Icons.account_balance_wallet_outlined,
                      "Wallet",
                      trailingText: "Manage tokens",
                      onTap: () =>
                          _showSnackBar('Wallet management is coming soon.'),
                    ),
                    const SizedBox(height: 16),
                    _buildSectionTitle("PREFERENCES"),
                    _buildListTile(
                      Icons.track_changes,
                      "Search Radius",
                      trailingText: "20km",
                      onTap: () => _showSnackBar(
                        'Search radius settings are coming soon.',
                      ),
                    ),
                    _buildListTile(
                      Icons.notifications_none,
                      "Notifications",
                      trailingIcon: Icons.arrow_forward_ios,
                      onTap: () => _showSnackBar(
                        'Notification settings are coming soon.',
                      ),
                    ),
                    _buildListTile(
                      Icons.lock_outline,
                      "Privacy",
                      trailingIcon: Icons.arrow_forward_ios,
                      onTap: () =>
                          _showSnackBar('Privacy settings are coming soon.'),
                    ),
                    _buildListTile(
                      Icons.dark_mode_outlined,
                      "Appearance",
                      trailingText: "System",
                      onTap: () =>
                          _showSnackBar('Appearance settings are coming soon.'),
                    ),
                    const SizedBox(height: 40),
                  ],
                ),
              ),
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showSnackBar('Create a new swap listing soon.'),
        backgroundColor: const Color(0xFF4C8E63),
        shape: const CircleBorder(),
        child: const Icon(Icons.add, color: Colors.white, size: 30),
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
              const Icon(Icons.star_border, color: Colors.orange, size: 20),
            if (isToken)
              const Icon(Icons.bolt, color: Color(0xFF4C8E63), size: 20),
            if (isRating || isToken) const SizedBox(width: 4),
            Text(
              val,
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: isToken
                    ? const Color(0xFF4C8E63)
                    : const Color(0xFF222222),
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
    IconData? trailingIcon,
    String? trailingText,
    Color? trailingColor,
    VoidCallback? onTap,
  }) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 4),
      child: ListTile(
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
            if (trailingText != null && (trailingIcon != null || onTap != null))
              const SizedBox(width: 4),
            if (trailingIcon != null || onTap != null)
              Icon(
                trailingIcon ?? Icons.arrow_forward_ios,
                size: 14,
                color: Colors.grey.shade400,
              ),
          ],
        ),
        onTap: onTap,
      ),
    );
  }
}
