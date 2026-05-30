// ============================================================
// presentation/screens/splash_screen.dart — CJM Design
// ============================================================

import 'package:flutter/material.dart';
import 'package:animate_do/animate_do.dart';
import '../../core/constants/app_theme.dart';
import 'auth/login_selection_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(milliseconds: 2800), () {
      if (mounted) {
        Navigator.of(context).pushReplacement(
          PageRouteBuilder(
            pageBuilder: (_, __, ___) => const LoginSelectionScreen(),
            transitionDuration: const Duration(milliseconds: 500),
            transitionsBuilder: (_, animation, __, child) =>
                FadeTransition(opacity: animation, child: child),
          ),
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF003D28), AppTheme.primaryGreen, AppTheme.lightGreen],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Stack(
          children: [
            // Cercle décoratif haut-droite
            Positioned(
              top: -60, right: -60,
              child: Container(
                width: 220, height: 220,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white.withOpacity(0.05),
                ),
              ),
            ),
            // Cercle décoratif bas-gauche
            Positioned(
              bottom: -80, left: -40,
              child: Container(
                width: 280, height: 280,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white.withOpacity(0.05),
                ),
              ),
            ),

            // Contenu principal
            Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Logo
                  FadeInDown(
                    duration: const Duration(milliseconds: 700),
                    child: Container(
                      width: 110, height: 110,
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.15),
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white.withOpacity(0.4), width: 2.5),
                      ),
                      child: Image.asset( 'assets/images/logo.png',width: 60,height: 60,),
                    ),
                  ),

                  const SizedBox(height: 28),

                  FadeInUp(
                    delay: const Duration(milliseconds: 300),
                    child: const Text('Club des Jeunes Motivés',
                      style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800,
                        color: Colors.white, letterSpacing: 0.5)),
                  ),

                  const SizedBox(height: 8),

                  FadeInUp(
                    delay: const Duration(milliseconds: 450),
                    child: Text('Gestion de présence QR Code',
                      style: TextStyle(fontSize: 14, color: Colors.white.withOpacity(0.8))),
                  ),

                  const SizedBox(height: 60),

                  FadeIn(
                    delay: const Duration(milliseconds: 700),
                    child: const SizedBox(
                      width: 36, height: 36,
                      child: CircularProgressIndicator(
                        color: Colors.white, strokeWidth: 3),
                    ),
                  ),
                ],
              ),
            ),

            // Version bas
            Positioned(
              bottom: 32, left: 0, right: 0,
              child: Text('v1.0.0 — CJM 2026',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.white.withOpacity(0.5), fontSize: 12)),
            ),
          ],
        ),
      ),
    );
  }
}
