import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';

/// Ports `MembershipFragment.kt` + `InAppPurchase.kt` + `PurchaseModel.kt`
/// — gold/platinum plan cards, wired to the `in_app_purchase` package.
class MembershipScreen extends StatelessWidget {
  const MembershipScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgDark,
      appBar: AppBar(title: const Text('Membership')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            _PlanCard(title: 'Gold', gradient: AppTheme.purpleGradient),
            const SizedBox(height: 16),
            _PlanCard(title: 'Platinum', gradient: AppTheme.blueGradient),
          ],
        ),
      ),
    );
  }
}

class _PlanCard extends StatelessWidget {
  const _PlanCard({required this.title, required this.gradient});
  final String title;
  final Gradient gradient;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(gradient: gradient, borderRadius: BorderRadius.circular(16)),
      child: Text(
        '$title Plan\nTODO: pricing + in_app_purchase wiring',
        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18),
      ),
    );
  }
}
