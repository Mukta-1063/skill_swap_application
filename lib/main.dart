import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:skill_swap_project/app.dart';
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
      child: const SkillSwapApp(),
    ),
  );
}
