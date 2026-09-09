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
import '../../core/services/notification_service.dart';
import '../nifty_tips/nifty_tips_screen.dart';
// --- Preview ---
import '../../core/widgets/preview_wrapper.dart';
import '../../core/preview/mock_providers.dart';

/// Updated HomeShell with the custom floating bottom navigation bar.
class HomeShell extends ConsumerStatefulWidget {
  const HomeShell({super.key});

  @override
  ConsumerState<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends ConsumerState<HomeShell> {
  @override
  void initState() {
    super.initState();
    // Listen for notification clicks for conditional navigation
    NotificationService.instance.clickStream.listen(_handleNotificationClick);

    // Check for initial notification click if app was terminated
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final pendingData = NotificationService.instance.pendingClickData;
      if (pendingData != null) {
        _handleNotificationClick(pendingData);
      }
    });
  }

  void _handleNotificationClick(Map<String, dynamic> data) {
    if (!mounted) return;

    final title = (data['title'] ?? '').toString().toLowerCase();
    final body = (data['body'] ?? '').toString().toLowerCase();

    if (title.contains('ipo') || body.contains('ipo')) {
      setState(() => _index = 1);
    } else if (title.contains('special tips') ||
        body.contains('special tips') ||
        title.contains('f&o tip') ||
        body.contains('f&o tip')) {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (context) => const NiftyTipsScreen()),
      );
    }
  }

  int _index = 0;

  static const _screens = [
    HomeScreen(),
    NiftyTipsScreen(),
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
          selectedLabelStyle: const TextStyle(height: 1.5, fontSize: 12),
          unselectedLabelStyle: const TextStyle(height: 1.5, fontSize: 12),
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
              label: 'F&O',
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

void main() {
  runApp(
    PreviewWrapper(
      overrides: MockProviders.common,
      child: const HomeShell(),
    ),
  );
}
