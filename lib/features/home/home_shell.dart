import 'package:dit_flutter/features/ipo/ipo_screen.dart';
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
    IpoScreen(),
    TrustBoxScreen(),
    MembershipScreen(),
    ProfileScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    final unreadTips = ref.watch(unreadTipsCountProvider);

    return Scaffold(
      backgroundColor: AppColors.bgDark,
      body: IndexedStack(index: _index, children: _screens),
      bottomNavigationBar: Theme(
        data: ThemeData(
          splashColor: Colors.transparent,
          highlightColor: Colors.transparent,
        ),
        child: BottomNavigationBar(
          currentIndex: _index,
          onTap: (index) {
            if (index == 1) {
              ref.read(unreadTipsCountProvider.notifier).reset();
            }
            setState(() => _index = index);
          },
          backgroundColor: AppColors.bgDarkCard,
          type: BottomNavigationBarType.fixed,
          selectedItemColor: AppColors.neonPurple,
          unselectedItemColor: AppColors.textSecondary,
          selectedFontSize: 12,
          unselectedFontSize: 12,
          elevation: 8,
          items: [
            const BottomNavigationBarItem(
              icon: Icon(Icons.home_filled),
              label: 'Home',
            ),
            BottomNavigationBarItem(
              icon: Badge(
                label: Text('$unreadTips'),
                isLabelVisible: unreadTips > 0,
                child: const Icon(Icons.lightbulb_outline_rounded),
              ),
              label: 'Ipo',
            ),
            const BottomNavigationBarItem(
              icon: Icon(Icons.shield_outlined),
              label: 'Trust Box',
            ),
            const BottomNavigationBarItem(
              icon: Icon(Icons.workspace_premium_outlined),
              label: 'Premium',
            ),
            const BottomNavigationBarItem(
              icon: Icon(Icons.person_pin),
              label: 'Profile',
            ),
          ],
        ),
      ),
    );
  }
}
