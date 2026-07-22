import 'package:dit_flutter/features/trustBox/trustbox_screen.dart';
import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../tips/tips_screen.dart';
import '../ipo/ipo_screen.dart';
import '../membership/membership_screen.dart';
import '../profile/profile_screen.dart';
import 'home_screen.dart';

/// Updated HomeShell with the custom floating bottom navigation bar.
class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _index = 0;

  static const _screens = [
    HomeScreen(),
    TipsScreen(),
    TrustBoxScreen(),
    MembershipScreen(),
    ProfileScreen(), // Placeholder for the 6th item if needed
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgDark,
      body: Stack(
        children: [
          IndexedStack(index: _index, children: _screens),

          // Custom Bottom Navigation Bar
          Positioned(
            left: 16,
            right: 16,
            bottom: 24,
            child: Container(
              height: 72,
              decoration: BoxDecoration(
                color: const Color(0xFF161B22).withOpacity(0.95),
                borderRadius: BorderRadius.circular(36),
                border: Border.all(color: Colors.white.withOpacity(0.1)),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.4),
                    blurRadius: 20,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _buildNavItem(0, Icons.home_filled),
                  _buildNavItem(1, Icons.lightbulb_outline_rounded),
                  _buildNavItem(2, Icons.shield_outlined),
                  _buildNavItem(3, Icons.workspace_premium_outlined),
                  _buildNavItem(4, Icons.person_pin),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNavItem(int index, IconData icon) {
    final isSelected = _index == index;
    return GestureDetector(
      onTap: () => setState(() => _index = index),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: isSelected
            ? BoxDecoration(
                color: Colors.white.withOpacity(0.05),
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white.withOpacity(0.1)),
              )
            : null,
        child: Icon(
          icon,
          color: isSelected ? AppColors.neonPurple : AppColors.textSecondary,
          size: 26,
        ),
      ),
    );
  }
}
