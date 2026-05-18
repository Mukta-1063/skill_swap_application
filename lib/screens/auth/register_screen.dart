import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:skill_swap_project/providers/auth_provider.dart';
import 'package:skill_swap_project/providers/profile_provider.dart';
import 'package:skill_swap_project/screens/main_wrapper.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final nameController = TextEditingController();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();

  String selectedOfferSkill = 'Bengali';
  String selectedLearnSkill = 'Python';

  final List<String> skillsList = [
    'Bengali',
    'English',
    'Math',
    'Video Editing',
    'Python',
    'Flutter',
    'Web Development',
  ];

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    return Scaffold(
      backgroundColor: const Color(0xFFFCFAF6),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24.0),
          child: Center(
            child: SingleChildScrollView(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text(
                    "Create Account",
                    style: TextStyle(
                      fontSize: 32,
                      fontWeight: FontWeight.bold,
                      fontFamily: 'Times New Roman',
                      color: Color(0xFF222222),
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    "Join the skill swapping community",
                    style: TextStyle(
                      fontSize: 16,
                      fontFamily: 'Times New Roman',
                      color: Colors.grey,
                    ),
                  ),
                  const SizedBox(height: 24),
                  Container(
                    padding: const EdgeInsets.all(24.0),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(color: const Color(0xFFEFEFEF)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          "Full Name",
                          style: TextStyle(
                            fontSize: 14,
                            fontFamily: 'Times New Roman',
                            color: Colors.grey,
                          ),
                        ),
                        const SizedBox(height: 6),
                        TextField(
                          controller: nameController,
                          decoration: InputDecoration(
                            hintText: "Enter your full name",
                            prefixIcon: const Icon(
                              Icons.person_outline,
                              color: Colors.grey,
                            ),
                            filled: true,
                            fillColor: const Color(0xFFF7F5F0),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide.none,
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        const Text(
                          "Email Address",
                          style: TextStyle(
                            fontSize: 14,
                            fontFamily: 'Times New Roman',
                            color: Colors.grey,
                          ),
                        ),
                        const SizedBox(height: 6),
                        TextField(
                          controller: emailController,
                          decoration: InputDecoration(
                            hintText: "Enter your email",
                            prefixIcon: const Icon(
                              Icons.email_outlined,
                              color: Colors.grey,
                            ),
                            filled: true,
                            fillColor: const Color(0xFFF7F5F0),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide.none,
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        const Text(
                          "Password",
                          style: TextStyle(
                            fontSize: 14,
                            fontFamily: 'Times New Roman',
                            color: Colors.grey,
                          ),
                        ),
                        const SizedBox(height: 6),
                        TextField(
                          controller: passwordController,
                          obscureText: true,
                          decoration: InputDecoration(
                            hintText: "Create a password",
                            prefixIcon: const Icon(
                              Icons.lock_outline,
                              color: Colors.grey,
                            ),
                            filled: true,
                            fillColor: const Color(0xFFF7F5F0),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide.none,
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        const Text(
                          "What can you teach?",
                          style: TextStyle(
                            fontSize: 14,
                            fontFamily: 'Times New Roman',
                            color: Colors.grey,
                          ),
                        ),
                        const SizedBox(height: 6),
                        DropdownButtonFormField<String>(
                          initialValue: selectedOfferSkill,
                          decoration: InputDecoration(
                            prefixIcon: const Icon(
                              Icons.school_outlined,
                              color: Colors.grey,
                            ),
                            filled: true,
                            fillColor: const Color(0xFFF7F5F0),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide.none,
                            ),
                          ),
                          items: skillsList
                              .map(
                                (skill) => DropdownMenuItem(
                                  value: skill,
                                  child: Text(skill),
                                ),
                              )
                              .toList(),
                          onChanged: (value) =>
                              setState(() => selectedOfferSkill = value!),
                        ),
                        const SizedBox(height: 16),
                        const Text(
                          "What do you want to learn?",
                          style: TextStyle(
                            fontSize: 14,
                            fontFamily: 'Times New Roman',
                            color: Colors.grey,
                          ),
                        ),
                        const SizedBox(height: 6),
                        DropdownButtonFormField<String>(
                          initialValue: selectedLearnSkill,
                          decoration: InputDecoration(
                            prefixIcon: const Icon(
                              Icons.search_outlined,
                              color: Colors.grey,
                            ),
                            filled: true,
                            fillColor: const Color(0xFFF7F5F0),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide.none,
                            ),
                          ),
                          items: skillsList
                              .map(
                                (skill) => DropdownMenuItem(
                                  value: skill,
                                  child: Text(skill),
                                ),
                              )
                              .toList(),
                          onChanged: (value) =>
                              setState(() => selectedLearnSkill = value!),
                        ),
                        const SizedBox(height: 24),
                        authProvider.isLoading
                            ? const Center(
                                child: CircularProgressIndicator(
                                  color: Color(0xFF4C8E63),
                                ),
                              )
                            : SizedBox(
                                width: double.infinity,
                                height: 54,
                                child: ElevatedButton(
                                  onPressed: () async {
                                    final success = await authProvider.register(
                                      nameController.text,
                                      emailController.text,
                                      passwordController.text,
                                      teaches: selectedOfferSkill,
                                      learns: selectedLearnSkill,
                                    );
                                    if (!context.mounted) return;
                                    if (success) {
                                      Provider.of<ProfileProvider>(
                                        context,
                                        listen: false,
                                      ).setProfile(authProvider.currentUser!);
                                      ScaffoldMessenger.of(
                                        context,
                                      ).showSnackBar(
                                        const SnackBar(
                                          content: Text(
                                            "Registration Successful!",
                                          ),
                                        ),
                                      );
                                      Navigator.pushReplacement(
                                        context,
                                        MaterialPageRoute(
                                          builder: (context) =>
                                              const MainWrapper(),
                                        ),
                                      );
                                    } else {
                                      ScaffoldMessenger.of(
                                        context,
                                      ).showSnackBar(
                                        const SnackBar(
                                          content: Text(
                                            "Registration failed. Email may already be registered or fields are empty.",
                                          ),
                                        ),
                                      );
                                    }
                                  },
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: const Color(0xFF4C8E63),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(30),
                                    ),
                                  ),
                                  child: const Text(
                                    "Register",
                                    style: TextStyle(
                                      fontFamily: 'Times New Roman',
                                      fontSize: 18,
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text(
                      "Already have an account? Log In",
                      style: TextStyle(
                        fontFamily: 'Times New Roman',
                        fontSize: 16,
                        color: Color(0xFF4C8E63),
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
