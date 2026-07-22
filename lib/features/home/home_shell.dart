import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../tips/tips_screen.dart';
import '../ipo/ipo_screen.dart';
import '../membership/membership_screen.dart';
import '../profile/profile_screen.dart';
import 'home_screen.dart';

/// Ports `MainActivity.kt`'s bottom navigation + `TabsPagerAdapter.kt`,
/// which previously hosted HomeFragment, TipsFragment (short/long term),
/// IPOFragment, MembershipFragment, MoreFragment/ProfileFragment.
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
    IpoScreen(),
    MembershipScreen(),
    ProfileScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgDark,
      body: IndexedStack(index: _index, children: _screens),
      bottomNavigationBar: NavigationBar(
        backgroundColor: AppColors.bgDarkCard,
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() => _index = i),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home_outlined), selectedIcon: Icon(Icons.home), label: 'Home'),
          NavigationDestination(icon: Icon(Icons.trending_up_outlined), selectedIcon: Icon(Icons.trending_up), label: 'Tips'),
          NavigationDestination(icon: Icon(Icons.rocket_launch_outlined), selectedIcon: Icon(Icons.rocket_launch), label: 'IPO'),
          NavigationDestination(icon: Icon(Icons.workspace_premium_outlined), selectedIcon: Icon(Icons.workspace_premium), label: 'Membership'),
          NavigationDestination(icon: Icon(Icons.person_outline), selectedIcon: Icon(Icons.person), label: 'Profile'),
        ],
      ),
    );
  }
}
