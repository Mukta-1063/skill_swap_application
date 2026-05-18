import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:skill_swap_project/providers/auth_provider.dart';
import 'package:skill_swap_project/providers/chat_provider.dart';
import 'package:skill_swap_project/providers/notification_provider.dart';
import 'package:skill_swap_project/providers/profile_provider.dart';
import 'package:skill_swap_project/providers/skill_provider.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => ChatProvider()),
        ChangeNotifierProvider(create: (_) => NotificationProvider()),
        ChangeNotifierProvider(
          create: (_) => ProfileProvider()..loadUserProfile(),
        ),
        ChangeNotifierProvider(create: (_) => SkillProvider()),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'SkillSwap',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        fontFamily: 'Times New Roman',
        primaryColor: const Color(0xFF4C8E63),
        scaffoldBackgroundColor: const Color(0xFFFCFAF6),
      ),
      home: const Scaffold(body: Center(child: Text('SkillSwap Initialized'))),
    );
  }
}
