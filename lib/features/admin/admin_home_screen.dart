import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/config/env_config.dart';
import '../../core/theme/app_colors.dart';
import '../../core/providers/admin_providers.dart';
import 'membership_requests_screen.dart';
import 'user_management_screen.dart';
import 'ipo_management_screen.dart';
// --- Preview ---
import '../../core/widgets/preview_wrapper.dart';
import '../../core/preview/mock_providers.dart';

class AdminHomeScreen extends ConsumerStatefulWidget {
  const AdminHomeScreen({super.key});

  @override
  ConsumerState<AdminHomeScreen> createState() => _AdminHomeScreenState();
}

class _AdminHomeScreenState extends ConsumerState<AdminHomeScreen> {
  @override
  void initState() {
    super.initState();
    // Reset new user count when admin opens the panel
    Future.microtask(() {
      ref.read(adminStatsProvider.notifier).resetNewUserCount();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgDark,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Admin Panel',
                style: TextStyle(
                    color: Colors.white, fontWeight: FontWeight.bold)),
            Text(
              'Environment: ${EnvConfig.firebaseRoot}',
              style: TextStyle(
                color: EnvConfig.firebaseRoot == 'Live'
                    ? AppColors.neonRed
                    : AppColors.neonGreen,
                fontSize: 12,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          _buildAdminCard(
            context,
            title: 'Membership Requests',
            subtitle: 'Approve or reject plan upgrades',
            icon: Icons.card_membership_rounded,
            color: AppColors.neonGold,
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(
                  builder: (context) => const MembershipRequestsScreen()),
            ),
          ),
          const SizedBox(height: 16),
          _buildAdminCard(
            context,
            title: 'User Management',
            subtitle: 'View and manage app users',
            icon: Icons.people_alt_rounded,
            color: AppColors.neonBlue,
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(
                  builder: (context) => const UserManagementScreen()),
            ),
          ),
          const SizedBox(height: 16),
          _buildAdminCard(
            context,
            title: 'IPO Management',
            subtitle: 'Add or edit IPO listings',
            icon: Icons.trending_up_rounded,
            color: AppColors.neonRed,
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(
                  builder: (context) => const IpoManagementScreen()),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAdminCard(
    BuildContext context, {
    required String title,
    required String subtitle,
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: AppColors.bgDarkCard,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: Colors.white.withValues(alpha: 0.05)),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: color, size: 28),
            ),
            const SizedBox(width: 20),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: const TextStyle(
                        color: AppColors.textSecondary, fontSize: 13),
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right, color: AppColors.textMuted),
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
      child: const AdminHomeScreen(),
    ),
  );
}
