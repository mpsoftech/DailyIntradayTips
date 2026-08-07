import 'package:dit_flutter/features/trustBox/trustbox_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/theme/app_colors.dart';
import '../tips/tips_screen.dart';
import '../membership/membership_screen.dart';
import '../profile/profile_screen.dart';
import 'home_screen.dart';
import '../../core/providers/notification_providers.dart';

/// Updated HomeShell with the custom floating bottom navigation bar.
class HomeShell extends ConsumerStatefulWidget {
  const HomeShell({super.key});

  @override
  ConsumerState<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends ConsumerState<HomeShell> {
  int _index = 0;

  static const _screens = [
    HomeScreen(),
    TipsScreen(),
    TrustBoxScreen(),
    MembershipScreen(),
    ProfileScreen(),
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
    final unreadTips = ref.watch(unreadTipsCountProvider);

    return GestureDetector(
      onTap: () {
        if (index == 1) {
          ref.read(unreadTipsCountProvider.notifier).reset();
        }
        setState(() => _index = index);
      },
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Container(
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
              color:
                  isSelected ? AppColors.neonPurple : AppColors.textSecondary,
              size: 26,
            ),
          ),
          if (index == 1 && unreadTips > 0)
            Positioned(
              top: 4,
              right: 4,
              child: Container(
                padding: const EdgeInsets.all(4),
                decoration: const BoxDecoration(
                  color: AppColors.red,
                  shape: BoxShape.circle,
                ),
                constraints: const BoxConstraints(
                  minWidth: 16,
                  minHeight: 16,
                ),
                child: Text(
                  '$unreadTips',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
