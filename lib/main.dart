import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:skill_swap_project/app.dart';
import 'package:skill_swap_project/providers/auth_provider.dart';
import 'package:skill_swap_project/providers/chat_provider.dart';
import 'package:skill_swap_project/providers/notification_provider.dart';
import 'package:skill_swap_project/providers/profile_provider.dart';
import 'package:skill_swap_project/providers/skill_provider.dart';
import 'package:skill_swap_project/providers/discover_provider.dart';
import 'package:skill_swap_project/providers/swap_provider.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  try {
    await Supabase.initialize(
      url: 'https://kkuwpapmzgigyjkzhzsx.supabase.co',
      anonKey: 'sb_publishable_UpGk5KXikvkfe-w8-F2ZPg_-8Gd5-0B',
    );
    debugPrint("✅ Supabase connected successfully!");
  } catch (e) {
    debugPrint("❌ Supabase connection failed: $e");
  }

  final prefs = await SharedPreferences.getInstance();
  final hasSeenOnboarding = prefs.getBool('hasSeenOnboarding') ?? false;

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
        ChangeNotifierProvider(create: (_) => DiscoverProvider()),
        ChangeNotifierProvider(create: (_) => SwapProvider()),
      ],
      child: ScreenUtilInit(
        designSize: const Size(360, 690),
        minTextAdapt: true,
        splitScreenMode: true,
        builder: (context, child) {
          return SkillSwapApp(hasSeenOnboarding: hasSeenOnboarding);
        },
      ),
    ),
  );
}
