import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../core/network/api_client.dart';
import '../../core/theme/app_colors.dart';
import '../profile/profile_provider.dart';
import 'payment_dialog.dart';
// --- Preview ---
import '../../core/widgets/preview_wrapper.dart';
import '../../core/preview/mock_providers.dart';

class MembershipDialog extends ConsumerWidget {
  const MembershipDialog({super.key});

  static void show(BuildContext context, WidgetRef ref) {
    if (ref.read(userProvider).value?.isPremium ?? false) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('You are already a Premium Member!')),
      );
      return;
    }

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => const MembershipDialog(),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(userProvider).value;

    return Container(
      decoration: const BoxDecoration(
        color: AppColors.bgDarkCard,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(32),
          topRight: Radius.circular(32),
        ),
      ),
      padding: const EdgeInsets.fromLTRB(24, 20, 24, 40),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Close button and Crown
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                if (user != null)
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: AppColors.neonGold.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                          color: AppColors.neonGold.withValues(alpha: 0.2)),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.stars,
                            color: AppColors.neonGold, size: 16),
                        const SizedBox(width: 4),
                        Text(
                          '${user.coins}',
                          style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 14),
                        ),
                      ],
                    ),
                  )
                else
                  const SizedBox(width: 32),
                const Icon(Icons.workspace_premium,
                    color: AppColors.neonGold, size: 48),
                GestureDetector(
                  onTap: () => Navigator.pop(context),
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.1),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.close,
                        color: Colors.white70, size: 20),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            const Text(
              'Premium Access',
              style: TextStyle(
                color: Colors.white,
                fontSize: 26,
                fontWeight: FontWeight.bold,
                fontFamily: 'MontserratSemiBold',
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Join our elite traders community',
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.6),
                fontSize: 15,
              ),
            ),
            const SizedBox(height: 32),

            // Benefits
            _buildBenefitItem('Real-time Verified Profit Tips'),
            const SizedBox(height: 16),
            _buildBenefitItem('Priority Buy/Sell Signals'),
            const SizedBox(height: 16),
            _buildBenefitItem('Direct Admin Support Access'),

            const SizedBox(height: 40),

            // Platinum Plan
            _buildPlanSection(
              context,
              ref,
              title: 'PLATINUM',
              subtitle: '3 Months Full Access',
              price: '₹2100',
              coinPrice: 2500,
              months: 3,
              badge: 'Best Value',
              color: AppColors.neonCyan,
            ),

            const SizedBox(height: 24),

            // Gold Plan
            _buildPlanSection(
              context,
              ref,
              title: 'GOLD',
              subtitle: '1 Month Full Access',
              price: '₹999',
              coinPrice: 1000,
              months: 1,
              color: AppColors.neonGold,
            ),

            const SizedBox(height: 32),
            GestureDetector(
              onTap: () => Navigator.pop(context),
              child: Text(
                'Not now, I\'ll continue for free',
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.4),
                  fontSize: 14,
                  decoration: TextDecoration.underline,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPlanSection(
    BuildContext context,
    WidgetRef ref, {
    required String title,
    required String subtitle,
    required String price,
    required int coinPrice,
    required int months,
    required Color color,
    String? badge,
  }) {
    return Column(
      children: [
        GestureDetector(
          onTap: () {
            Navigator.pop(context);
            PaymentDialog.show(context, title, price);
          },
          child: _buildPlanCard(
            title: title,
            subtitle: subtitle,
            price: price,
            badge: badge,
            color: color,
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            const Expanded(child: Divider(color: Colors.white10)),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Text('OR',
                  style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.2),
                      fontSize: 10,
                      fontWeight: FontWeight.bold)),
            ),
            const Expanded(child: Divider(color: Colors.white10)),
          ],
        ),
        const SizedBox(height: 12),
        ElevatedButton(
          onPressed: () =>
              _handleCoinPurchase(context, ref, title, coinPrice, months),
          style: ElevatedButton.styleFrom(
            backgroundColor: color.withValues(alpha: 0.1),
            foregroundColor: color,
            minimumSize: const Size(double.infinity, 44),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
              side: BorderSide(color: color.withValues(alpha: 0.3)),
            ),
            elevation: 0,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.stars, size: 18),
              const SizedBox(width: 8),
              Text('Buy with $coinPrice Coins',
                  style: const TextStyle(fontWeight: FontWeight.bold)),
            ],
          ),
        ),
      ],
    );
  }

  Future<void> _handleCoinPurchase(
    BuildContext context,
    WidgetRef ref,
    String planName,
    int coinPrice,
    int months,
  ) async {
    final user = ref.read(userProvider).value;
    if (user == null) return;

    if (user.coins < coinPrice) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
            content: Text(
                'Insufficient coins. You need ${coinPrice - user.coins} more coins.')),
      );
      return;
    }

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.bgDarkCard,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: const Text('Confirm Purchase',
            style: TextStyle(color: Colors.white)),
        content: Text(
            'Are you sure you want to buy $planName Membership for $coinPrice coins?',
            style: const TextStyle(color: AppColors.textSecondary)),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.neonGold,
              foregroundColor: Colors.black,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12)),
            ),
            child: const Text('Buy Now'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      try {
        final expiry = DateTime.now().add(Duration(days: 30 * months));
        await ApiClient.instance.collection('Users').doc(user.uid).update({
          'coins': FieldValue.increment(-coinPrice),
          'status': 'premium',
          'plan': planName,
          'expiryDate': Timestamp.fromDate(expiry),
        });

        if (context.mounted) {
          Navigator.pop(context); // Close MembershipDialog
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
                backgroundColor: AppColors.neonGreen,
                content: Text(
                  'Congratulations! $planName Membership activated until ${DateFormat('dd MMM yyyy').format(expiry)}',
                  style: const TextStyle(color: Colors.white),
                )),
          );
        }
      } catch (e) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Error: $e')),
          );
        }
      }
    }
  }

  Widget _buildBenefitItem(String text) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(2),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: AppColors.neonGreen, width: 1.5),
          ),
          child: const Icon(Icons.check, color: AppColors.neonGreen, size: 12),
        ),
        const SizedBox(width: 12),
        Text(
          text,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 14,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }

  Widget _buildPlanCard({
    required String title,
    required String subtitle,
    required String price,
    required Color color,
    String? badge,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: color.withValues(alpha: 0.2)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    color: color,
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                    letterSpacing: 1,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: const TextStyle(color: Colors.white70, fontSize: 13),
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                price,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              if (badge != null)
                Text(
                  badge,
                  style: TextStyle(
                    color: color,
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

void main() {
  runApp(
    PreviewWrapper(
      overrides: MockProviders.common,
      child: const MembershipDialog(),
    ),
  );
}
