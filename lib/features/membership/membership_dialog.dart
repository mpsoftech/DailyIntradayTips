import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../profile/profile_provider.dart';
import 'payment_dialog.dart';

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
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.bgDarkCard,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(32),
          topRight: Radius.circular(32),
        ),
      ),
      padding: const EdgeInsets.fromLTRB(24, 20, 24, 40),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Close button and Crown
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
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
                  child:
                      const Icon(Icons.close, color: Colors.white70, size: 20),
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
          GestureDetector(
            onTap: () {
              Navigator.pop(context);
              PaymentDialog.show(context, 'PLATINUM', '₹1499');
            },
            child: _buildPlanCard(
              title: 'PLATINUM',
              subtitle: '3 Months Full Access',
              price: '₹1499',
              badge: 'Best Value',
              color: AppColors.neonCyan,
            ),
          ),
          const SizedBox(height: 16),

          // Gold Plan
          GestureDetector(
            onTap: () {
              Navigator.pop(context);
              PaymentDialog.show(context, 'GOLD', '₹999');
            },
            child: _buildPlanCard(
              title: 'GOLD',
              subtitle: '1 Month Full Access',
              price: '₹999',
              color: AppColors.neonGold,
            ),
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
    );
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
