// lib/features/auth/splash_page.dart
import 'package:flutter/material.dart';
import '../../core/navigation/app_routes.dart';
import '../../core/theme/app_theme.dart';

class SplashPage extends StatefulWidget {
  const SplashPage({super.key});

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage> {
  @override
  void initState() {
    super.initState();
    // Navigate to LoginPage after 2 seconds (or after your initialization)
    Future.delayed(const Duration(seconds: 2), () {
      if (mounted) {
        Navigator.of(context).pushReplacementNamed(AppRoutes.login);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        color: Colors.white, // or your background color
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Replace with your actual logo asset
              Image.asset(
                'assets/images/logo.png', // put your logo in assets/images
                width: 180,
                height: 180,
              ),
              const SizedBox(height: 20),
              const CircularProgressIndicator(
                color: AppColors.green,
              ),
            ],
          ),
        ),
      ),
    );
  }
}