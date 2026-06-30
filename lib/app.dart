import 'package:flutter/material.dart';
import 'package:skill_swap_project/screens/auth/get_started_screen.dart';
import 'package:skill_swap_project/screens/main_wrapper.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class SkillSwapApp extends StatelessWidget {
  const SkillSwapApp({super.key});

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
      home: hasActiveSession ? const MainWrapper() : const GetStartedScreen(),
    );
  }
}
