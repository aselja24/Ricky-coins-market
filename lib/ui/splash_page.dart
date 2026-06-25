import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';
import 'package:ricki_coins_market_asel/app_navigation.dart';

class SplashPage extends StatefulWidget {
  const SplashPage({super.key});

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage> {
  @override
  void initState() {
    super.initState();
    _navigatState();
  }

  void _navigatState() async {
    await Future.delayed(const Duration(seconds: 3));
    if (!mounted) return;
    final user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      Navigator.pushNamedAndRemoveUntil(
        context,
        AppNavigation.home,
            (route) => false,
      );
    } else {
      Navigator.pushNamedAndRemoveUntil(
        context,
        AppNavigation.login,
            (route) => false,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFF0F5),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Lottie.asset(
              'assets/lottie/coin.json',
              width: 250,
              height: 250,
              fit: BoxFit.contain,
            ),
            const SizedBox(height: 20),
            const Text(
              "Rick Coins",
              style: TextStyle(
                fontSize: 28, 
                fontWeight: FontWeight.w900, 
                color: Color(0xFF880E4F),
                letterSpacing: 1.2,
              ),
            ),
            const Text(
              "Community",
              style: TextStyle(
                fontSize: 16, 
                fontWeight: FontWeight.w500, 
                color: Colors.grey,
              ),
            ),
            const SizedBox(height: 40),
            const CircularProgressIndicator(
              color: Color(0xFFE91E8C),
              strokeWidth: 3,
            ),
          ],
        ),
      ),
    );
  }
}
