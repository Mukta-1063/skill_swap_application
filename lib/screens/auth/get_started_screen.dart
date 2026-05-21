import 'package:flutter/material.dart';
import 'package:skill_swap_project/screens/auth/login_screen.dart'; // আপনার লগইন পেজের ইমপোর্ট

class GetStartedScreen extends StatelessWidget {
  const GetStartedScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFCFAF6), // আপনার অলিভ থিমের সাথে ম্যাচিং
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 30),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Spacer(),
            // অ্যাপের লোগো বা ইলস্ট্রেশন
            const Icon(
              Icons.handshake_outlined,
              size: 100,
              color: Color(0xFF4C8E63),
            ),
            const SizedBox(height: 30),
            const Text(
              "SkillSwap",
              style: TextStyle(
                fontFamily: 'Times New Roman',
                fontSize: 42,
                fontWeight: FontWeight.bold,
                color: Color(0xFF4C8E63),
              ),
            ),
            const SizedBox(height: 15),
            const Text(
              "Learn from your neighbors. Trade skills without money. Grow your community.",
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: 'Times New Roman',
                fontSize: 18,
                color: Colors.grey,
              ),
            ),
            const Spacer(),
            // Get Started Button
            SizedBox(
              width: double.infinity,
              height: 55,
              child: ElevatedButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const LoginScreen(),
                    ),
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF4C8E63),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(30),
                  ),
                ),
                child: const Text(
                  "Get Started",
                  style: TextStyle(
                    fontFamily: 'Times New Roman',
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 50),
          ],
        ),
      ),
    );
  }
}
