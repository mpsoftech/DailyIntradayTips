import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';

/// Ports `TipsFragment.kt`, `ShortTermFragment.kt`, `LongTermFragment.kt`,
/// `AllTipsFragment.kt`, `FreeTipsAdapter.kt`, `PaidAdapter.kt`,
/// `SpecialTipsFragment.kt` — use a TabBar for Short-term / Long-term /
/// All / Special (membership-gated) tips.
class TipsScreen extends StatelessWidget {
  const TipsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 4,
      child: Scaffold(
        backgroundColor: AppColors.bgDark,
        appBar: AppBar(
          title: const Text('Tips'),
          bottom: const TabBar(
            tabs: [
              Tab(text: 'Short-term'),
              Tab(text: 'Long-term'),
              Tab(text: 'All'),
              Tab(text: 'Special'),
            ],
          ),
        ),
        body: const TabBarView(
          children: [
            Center(child: Text('Short-term tips', style: TextStyle(color: AppColors.textSecondary))),
            Center(child: Text('Long-term tips', style: TextStyle(color: AppColors.textSecondary))),
            Center(child: Text('All tips', style: TextStyle(color: AppColors.textSecondary))),
            Center(child: Text('Special / membership tips', style: TextStyle(color: AppColors.textSecondary))),
          ],
        ),
      ),
    );
  }
}
