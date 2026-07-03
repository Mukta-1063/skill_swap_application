import 'package:flutter/material.dart';
import 'package:skill_swap_project/screens/auth/get_started_screen.dart';
import 'package:skill_swap_project/screens/auth/login_screen.dart';
import 'package:skill_swap_project/screens/main_wrapper.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class SkillSwapApp extends StatelessWidget {
  final bool hasSeenOnboarding;

  const SkillSwapApp({super.key, required this.hasSeenOnboarding});

  @override
  Widget build(BuildContext context) {
    final hasActiveSession =
        Supabase.instance.client.auth.currentSession != null;

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'SkillSwap',
      theme: ThemeData(
        scaffoldBackgroundColor: const Color(0xFFFCFAF6),
        fontFamily: 'Times New Roman',
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF4C8E63),
          primary: const Color(0xFF4C8E63),
        ),
      ),
      home: hasActiveSession
          ? const MainWrapper()
          : hasSeenOnboarding
          ? const LoginScreen()
          : const GetStartedScreen(),
    );
  }
}
