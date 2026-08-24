import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../core/config/env_config.dart';
import '../../core/providers/app_info_provider.dart';
import '../../core/router/auth_state.dart';
import '../../core/theme/app_colors.dart';
import '../../core/models/user_model.dart';
import '../../core/providers/notification_providers.dart';
import '../../core/providers/view_tracker_provider.dart';
import '../home/home_provider.dart';
import '../membership/membership_dialog.dart';
import 'profile_provider.dart';
import 'payment_history_screen.dart';
import '../../core/services/app_review_service.dart';
import '../../core/providers/admin_providers.dart';
import '../../features/admin/admin_home_screen.dart';
// --- Preview ---
import '../../core/widgets/preview_wrapper.dart';
import '../../core/preview/mock_providers.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final userAsync = ref.watch(userProvider);
    final authState = ref.watch(authControllerProvider);

    return Scaffold(
      backgroundColor: AppColors.bgDark,
      body: SafeArea(
        child: userAsync.when(
          data: (user) => Stack(
            children: [
              SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Column(
                  children: [
                    const SizedBox(height: 32),

                    // Avatar & User Info
                    _buildProfileHeader(user),

                    const SizedBox(height: 32),

                    // Stats Row
                    _buildStatsRow(user),

                    const SizedBox(height: 24),

                    // Admin Section (Only visible to admins)
                    if (authState.isAdmin) ...[
                      _buildSectionHeader('ADMINISTRATION'),
                      _buildAdminSection(context, ref),
                      const SizedBox(height: 24),
                    ],

                    // Upgrade Banner
                    _buildUpgradeBanner(context, ref),

                    const SizedBox(height: 32),

                    // Account Section
                    _buildSectionHeader('ACCOUNT'),
                    _buildAccountSection(context),

                    const SizedBox(height: 24),

                    // Preferences Section
                    _buildSectionHeader('PREFERENCES'),
                    _buildPreferencesSection(),

                    const SizedBox(height: 32),

                    // Log Out Button
                    _buildLogoutButton(context, ref),

                    const SizedBox(height: 16),

                    // Version Info
                    ref.watch(packageInfoProvider).when(
                          data: (info) => Text(
                            'StockPro v${info.version}',
                            style: const TextStyle(
                                color: AppColors.textMuted, fontSize: 12),
                          ),
                          loading: () => const SizedBox.shrink(),
                          error: (_, __) => const Text(
                            'StockPro v1.8.8',
                            style: TextStyle(
                                color: AppColors.textMuted, fontSize: 12),
                          ),
                        ),

                    const SizedBox(height: 24),
                  ],
                ),
              ),

              // Notification FAB
              Positioned(
                bottom: 24,
                right: 20,
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                      color: AppColors.bgDark,
                      shape: BoxShape.circle,
                      border: Border.all(color: AppColors.neonGold, width: 1.5),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.neonGold.withValues(alpha: 0.2),
                          blurRadius: 10,
                        )
                      ]),
                  child: const Icon(Icons.notifications_none_rounded,
                      color: AppColors.neonGold, size: 28),
                ),
              ),
            ],
          ),
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (err, stack) => Center(child: Text('Error: $err')),
        ),
      ),
    );
  }

  Widget _buildProfileHeader(UserModel? user) {
    final initial =
        user?.name.isNotEmpty == true ? user!.name[0].toUpperCase() : 'G';
    return Column(
      children: [
        Stack(
          children: [
            Container(
              width: 100,
              height: 100,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: AppColors.neonGold, width: 3),
                gradient: const LinearGradient(
                  colors: [AppColors.neonPurple, Colors.deepPurple],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              alignment: Alignment.center,
              child: Text(
                initial,
                style: const TextStyle(
                    color: Colors.white,
                    fontSize: 40,
                    fontWeight: FontWeight.bold),
              ),
            ),
            Positioned(
              bottom: 0,
              right: 0,
              child: Container(
                padding: const EdgeInsets.all(4),
                decoration: const BoxDecoration(
                  color: AppColors.neonGold,
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.edit, color: Colors.black, size: 16),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Text(
          user?.name ?? 'Guest User',
          style: const TextStyle(
              color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
          decoration: BoxDecoration(
            color: Colors.orange,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.workspace_premium,
                  color: Colors.white, size: 12),
              const SizedBox(width: 4),
              Text(
                '${user?.plan.toUpperCase() ?? 'FREE'} Plan',
                style: const TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.bold),
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        Text(
          user?.phone ?? '0000000000',
          style: const TextStyle(color: AppColors.textSecondary, fontSize: 14),
        ),
      ],
    );
  }

  Widget _buildStatsRow(UserModel? user) {
    return Row(
      children: [
        _buildStatCard('${user?.coins ?? 0}', 'Coins', AppColors.neonGold),
        const SizedBox(width: 12),
        _buildStatCard(user?.accuracy ?? '95%', 'Accuracy Seen', Colors.green),
        const SizedBox(width: 12),
        _buildStatCard(
            '${user?.picksFollowed ?? 0}+', 'Picks Followed', Colors.white),
      ],
    );
  }

  Widget _buildStatCard(String value, String label, Color valueColor) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
          color: AppColors.bgDarkCard,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.white.withValues(alpha: 0.05)),
        ),
        child: Column(
          children: [
            Text(
              value,
              style: TextStyle(
                  color: valueColor, fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style:
                  const TextStyle(color: AppColors.textSecondary, fontSize: 11),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildUpgradeBanner(BuildContext context, WidgetRef ref) {
    return GestureDetector(
      onTap: () => MembershipDialog.show(context, ref),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.bgDarkCard,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: Colors.white.withValues(alpha: 0.05)),
        ),
        child: Row(
          children: [
            const Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Go Platinum',
                    style: TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.bold),
                  ),
                  SizedBox(height: 4),
                  Text(
                    'View Platinum options calls',
                    style:
                        TextStyle(color: AppColors.textSecondary, fontSize: 12),
                  ),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              decoration: BoxDecoration(
                color: AppColors.neonPurple,
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Text(
                'Upgrade',
                style:
                    TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Align(
        alignment: Alignment.centerLeft,
        child: Text(
          title,
          style: const TextStyle(
              color: AppColors.textMuted,
              fontSize: 12,
              fontWeight: FontWeight.bold,
              letterSpacing: 1.2),
        ),
      ),
    );
  }

  Widget _buildAccountSection(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.bgDarkCard,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.white.withValues(alpha: 0.05)),
      ),
      child: Column(
        children: [
          _buildProfileTile(
            icon: Icons.person,
            iconBg: Colors.deepPurple,
            title: 'Personal Details',
            subtitle: 'Name, phone, email',
          ),
          _buildDivider(),
          _buildProfileTile(
            icon: Icons.currency_rupee,
            iconBg: Colors.teal.shade900,
            iconColor: Colors.teal,
            title: 'Payment History',
            subtitle: 'Plans & transactions',
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(
                  builder: (context) => const PaymentHistoryScreen()),
            ),
          ),
          _buildDivider(),
          _buildProfileTile(
            icon: Icons.account_balance_wallet_outlined,
            iconBg: Colors.orange.withValues(alpha: 0.1),
            iconColor: Colors.orange,
            title: 'My Wallet',
            subtitle: 'Coins & rewards',
          ),
        ],
      ),
    );
  }

  Widget _buildAdminSection(BuildContext context, WidgetRef ref) {
    final newUsersCount = ref.watch(adminNotificationsCountProvider).value ?? 0;

    return Container(
      decoration: BoxDecoration(
        color: AppColors.bgDarkCard,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.neonGold.withValues(alpha: 0.2)),
      ),
      child: Column(
        children: [
          _buildProfileTile(
            icon: Icons.admin_panel_settings_rounded,
            iconBg: AppColors.neonGold.withValues(alpha: 0.1),
            iconColor: AppColors.neonGold,
            title: 'Admin Panel',
            subtitle: 'Manage memberships, IPOs & users',
            trailing: newUsersCount > 0
                ? Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: AppColors.red,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      '$newUsersCount',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  )
                : null,
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const AdminHomeScreen()),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPreferencesSection() {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.bgDarkCard,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.white.withValues(alpha: 0.05)),
      ),
      child: Column(
        children: [
          // _buildProfileTile(
          //   icon: Icons.notifications_none_rounded,
          //   iconBg: Colors.blue.withValues(alpha: 0.1),
          //   iconColor: Colors.blue,
          //   title: 'Notifications',
          //   subtitle: 'Price alerts, picks',
          // ),
          // _buildDivider(),
          // _buildProfileTile(
          //   icon: Icons.settings_outlined,
          //   iconBg: Colors.red.withValues(alpha: 0.1),
          //   iconColor: Colors.red,
          //   title: 'App Settings',
          //   subtitle: 'Theme, language',
          // ),
          _buildDivider(),
          _buildProfileTile(
            icon: Icons.star_outline_rounded,
            iconBg: Colors.amber.withValues(alpha: 0.1),
            iconColor: Colors.amber,
            title: 'Rate App',
            subtitle: 'Support us with a review',
            onTap: () => AppReviewService.instance.requestReviewManual(),
          ),
          _buildDivider(),
          _buildProfileTile(
            icon: Icons.help_outline_rounded,
            iconBg: Colors.purple.withValues(alpha: 0.1),
            iconColor: Colors.purple,
            title: 'Help & Support',
            subtitle: 'FAQs, contact us',
            onTap: () async {
              const message =
                  'Hello Support, I have a question regarding the DIT app.';
              final whatsappUrl =
                  'https://wa.me/${EnvConfig.primaryWhatsAppNumber}?text=${Uri.encodeComponent(message)}';
              if (await canLaunchUrl(Uri.parse(whatsappUrl))) {
                await launchUrl(Uri.parse(whatsappUrl),
                    mode: LaunchMode.externalApplication);
              }
            },
          ),
        ],
      ),
    );
  }

  Widget _buildProfileTile({
    required IconData icon,
    required Color iconBg,
    Color iconColor = Colors.white,
    required String title,
    required String subtitle,
    Widget? trailing,
    VoidCallback? onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(24),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: iconBg,
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: iconColor, size: 20),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: const TextStyle(
                        color: AppColors.textSecondary, fontSize: 12),
                  ),
                ],
              ),
            ),
            if (trailing != null) ...[
              trailing,
              const SizedBox(width: 8),
            ],
            const Icon(Icons.chevron_right,
                color: AppColors.textMuted, size: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildDivider() {
    return Divider(
        height: 1, color: Colors.white.withValues(alpha: 0.05), indent: 60);
  }

  Widget _buildLogoutButton(BuildContext context, WidgetRef ref) {
    return InkWell(
      onTap: () async {
        // Clear memory state
        ref.invalidate(homeProvider);
        ref.invalidate(viewedTipsProvider);
        ref.invalidate(unreadNiftyTipsCountProvider);
        ref.invalidate(unreadTipsCountProvider);
        ref.invalidate(userProvider);

        await ref.read(authControllerProvider.notifier).logout();
        if (context.mounted) context.go('/login');
      },
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
          color: AppColors.bgDarkCard,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.red.withValues(alpha: 0.2)),
        ),
        alignment: Alignment.center,
        child: const Text(
          'Log Out',
          style: TextStyle(
              color: AppColors.red, fontSize: 16, fontWeight: FontWeight.bold),
        ),
      ),
    );
  }
}

void main() {
  runApp(
    PreviewWrapper(
      overrides: MockProviders.common,
      child: const ProfileScreen(),
    ),
  );
}
