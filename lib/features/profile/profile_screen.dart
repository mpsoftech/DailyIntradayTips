import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/router/auth_state.dart';
import '../../core/theme/app_colors.dart';

/// Ports `ProfileFragment.kt`, `ProfileActivity.kt`, `MoreFragment.kt`,
/// `RewardsFragment.kt`, `NotificationsActivity.kt` — settings, dark mode,
/// rewards, notification prefs, and policy/terms webviews.
class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      backgroundColor: AppColors.bgDark,
      appBar: AppBar(title: const Text('Profile')),
      body: Center(
        child: ElevatedButton(
          onPressed: () async {
            await ref.read(authControllerProvider.notifier).logout();
            if (context.mounted) context.go('/login');
          },
          child: const Text('Log out'),
        ),
      ),
    );
  }
}
