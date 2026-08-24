import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../core/network/api_client.dart' show ApiClient;
import '../../core/theme/app_colors.dart';
import '../profile/profile_provider.dart';
import 'membership_provider.dart';
import 'payment_dialog.dart';
// --- Preview ---
import '../../core/widgets/preview_wrapper.dart';
import '../../core/preview/mock_providers.dart';

class MembershipScreen extends ConsumerStatefulWidget {
  const MembershipScreen({super.key});

  @override
  ConsumerState<MembershipScreen> createState() => _MembershipScreenState();
}

class _MembershipScreenState extends ConsumerState<MembershipScreen> {
  bool _isMonthly = true;

  @override
  Widget build(BuildContext context) {
    final pendingRequest = ref.watch(pendingMembershipRequestProvider);
    final userAsync = ref.watch(userProvider);
    final activeSubAsync = ref.watch(userSubscriptionProvider);

    return Scaffold(
      backgroundColor: AppColors.bgDark,
      body: SafeArea(
        child: userAsync.when(
          data: (user) => Stack(
            children: [
              SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 24),
                    _buildHeader(),
                    const SizedBox(height: 32),

                    // Active Membership Info
                    if (user != null && user.isPremium)
                      activeSubAsync.when(
                        data: (sub) => _buildActiveMembershipCard(user, sub),
                        loading: () => _buildActiveMembershipCard(user, null),
                        error: (_, __) =>
                            _buildActiveMembershipCard(user, null),
                      ),

                    // Pending Request Info
                    if (user == null || !user.isPremium)
                      pendingRequest.when(
                        data: (request) {
                          if (request == null) return const SizedBox.shrink();
                          return Container(
                            margin: const EdgeInsets.only(bottom: 24),
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: AppColors.neonGold.withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                color: AppColors.neonGold.withValues(
                                  alpha: 0.3,
                                ),
                              ),
                            ),
                            child: Row(
                              children: [
                                const Icon(
                                  Icons.info_outline_rounded,
                                  color: AppColors.neonGold,
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Text(
                                    'You have a pending upgrade request for ${request.planName}. Please wait for admin approval.',
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 13,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                        loading: () => const SizedBox.shrink(),
                        error: (_, __) => const SizedBox.shrink(),
                      ),

                    if (user == null || !user.isPremium) ...[
                      _buildPlanToggle(),
                      const SizedBox(height: 32),
                      _buildPlanCards(),
                      const SizedBox(height: 40),
                    ],

                    _buildBenefitsBar(),
                    const SizedBox(height: 24),
                  ],
                ),
              ),

              // // Notification FAB (Consistent with Home)
              // Positioned(
              //   bottom: 100,
              //   right: 20,
              //   child: Container(
              //     padding: const EdgeInsets.all(12),
              //     decoration: BoxDecoration(
              //         color: AppColors.bgDark,
              //         shape: BoxShape.circle,
              //         border: Border.all(color: AppColors.neonGold, width: 1.5),
              //         boxShadow: [
              //           BoxShadow(
              //             color: AppColors.neonGold.withValues(alpha: 0.2),
              //             blurRadius: 10,
              //           )
              //         ]),
              //     child: const Icon(Icons.notifications_none_rounded,
              //         color: AppColors.neonGold, size: 28),
              //   ),
              // ),
            ],
          ),
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (err, _) => Center(child: Text('Error: $err')),
        ),
      ),
    );
  }

  Widget _buildActiveMembershipCard(user, Map<String, dynamic>? subscription) {
    final bool isAdmin = user.status.toLowerCase() == 'admin';
    final expiryStr = isAdmin
        ? 'Admin Access'
        : (user.expiryDate != null
            ? DateFormat('MMM dd, yyyy').format(user.expiryDate!)
            : 'Active');

    final String status =
        subscription?['status'] ?? (isAdmin ? 'Permanent' : 'Premium Active');
    final String subId = subscription?['subscriptionId'] ?? '';

    return Container(
      margin: const EdgeInsets.only(bottom: 32),
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppColors.neonPurple.withValues(alpha: 0.2),
            AppColors.bgDarkCard,
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.neonPurple.withValues(alpha: 0.3)),
      ),
      child: Column(
        children: [
          const Icon(
            Icons.workspace_premium,
            color: AppColors.neonPurple,
            size: 48,
          ),
          const SizedBox(height: 16),
          Text(
            '${user.plan.toUpperCase()} Member',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            isAdmin
                ? 'You have permanent admin access'
                : 'Your premium subscription is $status',
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: 14,
            ),
          ),
          if (subId.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(
              'ID: $subId',
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.3),
                fontSize: 10,
              ),
            ),
          ],
          const SizedBox(height: 24),
          const Divider(color: Colors.white10),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.05),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Membership Status',
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 14,
                  ),
                ),
                Text(
                  status.toUpperCase(),
                  style: const TextStyle(
                    color: AppColors.neonGreen,
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.05),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Valid Until',
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 14,
                  ),
                ),
                Text(
                  expiryStr,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
          if (status == 'active' || status == 'completed') ...[
            const SizedBox(height: 24),
            const Text(
              'This is a one-time plan. No auto-renewal.',
              style: TextStyle(color: AppColors.textSecondary, fontSize: 12),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Choose Your Plan',
              style: TextStyle(
                color: Colors.white,
                fontSize: 28,
                fontWeight: FontWeight.bold,
                fontFamily: 'MontserratSemiBold',
              ),
            ),
            SizedBox(height: 4),
            Text(
              'Upgrade & Get Premium Benefits',
              style: TextStyle(color: AppColors.textSecondary, fontSize: 14),
            ),
          ],
        ),
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.05),
            shape: BoxShape.circle,
          ),
          child: const Icon(
            Icons.notifications_none_rounded,
            color: Colors.white,
            size: 24,
          ),
        ),
      ],
    );
  }

  Widget _buildPlanToggle() {
    return Container(
      padding: const EdgeInsets.all(6),
      decoration: BoxDecoration(
        color: AppColors.bgDarkCard,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Expanded(
            child: _buildToggleItem(
              'Monthly Plan',
              _isMonthly,
              () => setState(() => _isMonthly = true),
            ),
          ),
          Expanded(
            child: _buildToggleItem(
              'Annual Plan',
              !_isMonthly,
              () => setState(() => _isMonthly = false),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildToggleItem(String title, bool isSelected, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 48,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: isSelected ? AppColors.neonPurple : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Text(
          title,
          style: TextStyle(
            color: isSelected ? Colors.white : AppColors.textSecondary,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
            fontSize: 15,
          ),
        ),
      ),
    );
  }

  Widget _buildPlanCards() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Gold Plan
        Expanded(
          child: _buildPlanCard(
            title: 'GOLD',
            price: '₹999',
            period: '/ Month',
            subtext: 'Billed every month',
            features: ['Premium Tips', 'Personal Guidance', 'No Ads'],
            themeColor: AppColors.neonGold,
            buttonText: 'Get\nGold',
            isMostPopular: false,
          ),
        ),
        const SizedBox(width: 16),
        // Platinum Plan
        Expanded(
          child: _buildPlanCard(
            title: 'PLATINUM',
            price: '₹2100',
            period: '/ 3 Months',
            subtext: '(₹700 / Month)',
            features: ['Options Trading', 'Priority Support', 'Swing Picks'],
            themeColor: AppColors.neonPurple,
            buttonText: 'Get\nPlatinum',
            isMostPopular: true,
          ),
        ),
      ],
    );
  }

  Widget _buildPlanCard({
    required String title,
    required String price,
    required String period,
    required String subtext,
    required List<String> features,
    required Color themeColor,
    required String buttonText,
    bool isMostPopular = false,
  }) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.bgDarkCard.withValues(alpha: 0.5),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(
              color: themeColor.withValues(alpha: 0.4),
              width: 1.5,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 8),
              Row(
                children: [
                  Icon(Icons.workspace_premium, color: themeColor, size: 16),
                  const SizedBox(width: 6),
                  Text(
                    title,
                    style: TextStyle(
                      color: themeColor,
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Text(
                price,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                period,
                style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 13,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                subtext,
                style: TextStyle(
                  color: themeColor.withValues(alpha: 0.6),
                  fontSize: 11,
                ),
              ),
              const SizedBox(height: 20),
              ...features.map(
                (f) => Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(Icons.check, color: themeColor, size: 14),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          f,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                            height: 1.3,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
              GestureDetector(
                onTap: () => PaymentDialog.show(context, title, price),
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  decoration: BoxDecoration(
                    color: AppColors.neonPurple,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    buttonText,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 13,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        if (isMostPopular)
          Positioned(
            top: -12,
            left: 0,
            right: 0,
            child: Center(
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: AppColors.neonPurple,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Text(
                  'Most Popular',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildBenefitsBar() {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 10),
      decoration: BoxDecoration(
        color: AppColors.bgDarkCard,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withValues(alpha: 0.05)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _buildBenefitItem(Icons.security_outlined, 'No Ads'),
          _buildBenefitItem(Icons.track_changes_rounded, 'Accuracy'),
          _buildBenefitItem(Icons.notifications_none_rounded, 'Premium'),
          _buildBenefitItem(Icons.help_outline_rounded, 'Support'),
        ],
      ),
    );
  }

  Widget _buildBenefitItem(IconData icon, String label) {
    return Column(
      children: [
        Icon(icon, color: AppColors.textSecondary, size: 24),
        const SizedBox(height: 8),
        Text(
          label,
          style: const TextStyle(color: AppColors.textSecondary, fontSize: 11),
        ),
      ],
    );
  }
}

void main() {
  runApp(
    PreviewWrapper(
      overrides: MockProviders.common,
      child: const MembershipScreen(),
    ),
  );
}
