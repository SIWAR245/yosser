import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:yosser/core/backend/backend_status.dart';
import 'package:yosser/features/cart/provider/cart_provider.dart';
import 'package:yosser/features/favorites/provider/favorites_provider.dart';

import 'core/navigation/app_routes.dart';
import 'core/theme/app_theme.dart';
import 'features/auth/login_page.dart';
import 'features/auth/sign_up_page.dart';
import 'features/favorites/favorites_page.dart';
import 'features/home/main_shell.dart';
import 'features/info/about_page.dart';

class YosserApp extends StatelessWidget {
  const YosserApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => CartProvider()),
        ChangeNotifierProvider(create: (_) => FavoritesProvider()),
      ],
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'Yosser',
        theme: AppTheme.light,

        home: Builder(
          builder: (context) {
            if (!BackendStatus.isFirebaseReady) {
              return const LoginPage();
            }

            return StreamBuilder<User?>(
              stream: FirebaseAuth.instance.authStateChanges(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const _SplashScreen();
                }

                if (snapshot.hasData) {
                  return const MainShell();
                }

                return const LoginPage();
              },
            );
          },
        ),

        routes: {
          AppRoutes.login: (_) => const LoginPage(),
          AppRoutes.signUp: (_) => const SignUpPage(),
          AppRoutes.main: (_) => const MainShell(),
          AppRoutes.favorites: (_) => const FavoritesPage(),
          AppRoutes.about: (_) => const AboutPage(),
        },

        onUnknownRoute: (settings) {
          return MaterialPageRoute(
            builder: (_) => const LoginPage(),
          );
        },
      ),
    );
  }
}

class _SplashScreen extends StatefulWidget {
  const _SplashScreen();

  @override
  State<_SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<_SplashScreen> {
  @override
  void initState() {
    super.initState();
    // Sécurité: Si on reste bloqué trop longtemps, on force l'affichage de la page de login
    Future.delayed(const Duration(seconds: 8), () {
      if (mounted) {
        // On ne fait rien ici car le StreamBuilder devrait avoir pris le relais
        // Mais on pourrait ajouter un bouton "Passer" si besoin
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        color: Colors.white,
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Image.asset(
                'assets/images/logo.png',
                width: 180,
                height: 180,
                errorBuilder: (_, __, ___) => const Icon(
                  Icons.agriculture,
                  size: 120,
                  color: AppColors.green,
                ),
              ),
              const SizedBox(height: 24),
              const Text(
                'Yosser',
                style: const TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: AppColors.green,
                ),
              ),
              const SizedBox(height: 16),
              const CircularProgressIndicator(
                color: AppColors.green,
              ),
              const SizedBox(height: 20),
              const Text(
                "Initialisation...",
                style: TextStyle(color: Colors.grey, fontSize: 12),
              ),
            ],
          ),
        ),
      ),
    );
  }
}