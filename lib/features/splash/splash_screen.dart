import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';

/// Ports `SplashActivity.kt` (logo_popup animation + auth-state check
/// before routing to Login or Home).
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    // TODO: check AuthState / Firebase Auth current user, then
    // context.go('/home') or context.go('/login') once router redirect
    // logic in app_router.dart takes over (currently handled there).
    Future.delayed(const Duration(milliseconds: 1200), () {
      if (mounted) {
        // Router redirect handles the destination based on auth state.
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgDark,
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ShaderMask(
              shaderCallback: (bounds) => const LinearGradient(
                colors: [AppColors.neonPurple, AppColors.neonCyan],
              ).createShader(bounds),
              child: const Text(
                'DIT',
                style: TextStyle(
                  fontSize: 48,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Daily Intraday Tips',
              style: TextStyle(color: AppColors.textSecondary),
            ),
          ],
        ),
      ),
    );
  }
}
