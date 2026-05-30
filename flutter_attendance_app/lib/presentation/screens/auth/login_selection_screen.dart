// ============================================================
// presentation/screens/auth/login_selection_screen.dart
// Écran d'accueil CJM — style image de référence
// ============================================================

import 'package:flutter/material.dart';
import 'package:animate_do/animate_do.dart';
import '../../../core/constants/app_theme.dart';
import 'admin_login_screen.dart';
import 'user_login_screen.dart';

class LoginSelectionScreen extends StatelessWidget {
  const LoginSelectionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.background,
      body: Column(
        children: [
          _CjmHeader(),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 28),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const SizedBox(height: 20),
                  FadeInUp(
                    delay: const Duration(milliseconds: 200),
                    child: _RoleButton(
                      icon: Icons.shield_outlined,
                      label: 'espace RH',
                      onTap: () => Navigator.push(context,
                        MaterialPageRoute(builder: (_) => const AdminLoginScreen())),
                    ),
                  ),
                  const SizedBox(height: 16),
                  FadeInUp(
                    delay: const Duration(milliseconds: 350),
                    child: _RoleButton(
                      icon: Icons.qr_code_2_rounded,
                      label: 'espace membre',
                      onTap: () => Navigator.push(context,
                        MaterialPageRoute(builder: (_) => const UserLoginScreen())),
                    ),
                  ),
                  const SizedBox(height: 40),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(bottom: 28),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.bolt_rounded, color: AppTheme.primaryGreen, size: 18),
                const SizedBox(width: 6),
                Text('JEUNES MOTIVÉS', style: TextStyle(
                  color: AppTheme.primaryGreen, fontSize: 12,
                  fontWeight: FontWeight.w800, letterSpacing: 2,
                )),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _CjmHeader extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 280,
      child: Stack(
        children: [
          Container(
            width: double.infinity,
            height: 280,
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFF004D35), AppTheme.primaryGreen],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
            ),
          ),
          Positioned(
            bottom: 0, left: 0, right: 0,
            child: CustomPaint(
              size: Size(MediaQuery.of(context).size.width, 80),
              painter: _WavePainter(),
            ),
          ),
          Positioned(
            top: 0, left: 24, right: 24, bottom: 40,
            child: SafeArea(
              child: FadeInDown(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      width: 80, height: 80,
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.15),
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white.withOpacity(0.5), width: 2),
                      ),
                      child: Image.asset( 'assets/images/logo.png',width: 44,height: 44,),
                    ),
                    const SizedBox(height: 16),
                    const Text('club des jeunes Motivés',
                      style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w800)),
                    const SizedBox(height: 6),
                    Text("scanner le qr pour s'enregistrer",
                      style: TextStyle(color: Colors.white.withOpacity(0.85), fontSize: 13)),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _RoleButton extends StatefulWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  const _RoleButton({required this.icon, required this.label, required this.onTap});

  @override
  State<_RoleButton> createState() => _RoleButtonState();
}

class _RoleButtonState extends State<_RoleButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => setState(() => _pressed = true),
      onTapUp: (_) { setState(() => _pressed = false); widget.onTap(); },
      onTapCancel: () => setState(() => _pressed = false),
      child: AnimatedScale(
        scale: _pressed ? 0.97 : 1.0,
        duration: const Duration(milliseconds: 100),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 18),
          decoration: BoxDecoration(
            color: AppTheme.primaryGreen,
            borderRadius: BorderRadius.circular(14),
          ),
          child: Row(
            children: [
              Container(
                width: 42, height: 42,
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(widget.icon, color: Colors.white, size: 22),
              ),
              const SizedBox(width: 16),
              Text(widget.label, style: const TextStyle(
                color: Colors.white, fontSize: 16, fontWeight: FontWeight.w700)),
              const Spacer(),
              const Icon(Icons.arrow_forward_ios_rounded, color: Colors.white70, size: 16),
            ],
          ),
        ),
      ),
    );
  }
}

class _WavePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = AppTheme.background..style = PaintingStyle.fill;
    final path = Path();
    path.moveTo(0, size.height * 0.55);
    path.quadraticBezierTo(size.width * 0.28, 0, size.width * 0.52, size.height * 0.45);
    path.quadraticBezierTo(size.width * 0.76, size.height * 0.9, size.width, size.height * 0.35);
    path.lineTo(size.width, size.height);
    path.lineTo(0, size.height);
    path.close();
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(_) => false;
}
