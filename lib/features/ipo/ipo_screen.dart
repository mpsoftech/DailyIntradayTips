import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';

/// Ports `IPOFragment.kt`, `CurrentIpoFragment.kt`, `ListedIpoFragment.kt`,
/// `IpoAdapter.kt`, `ListedIpoAdapter.kt`. Wire to
/// ApiClient.getCurrentIpo()/getListedIpo() and BASE_IPO_URL.
class IpoScreen extends StatelessWidget {
  const IpoScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        backgroundColor: AppColors.bgDark,
        appBar: AppBar(
          title: const Text('IPO'),
          bottom: const TabBar(
            tabs: [Tab(text: 'Current'), Tab(text: 'Listed')],
          ),
        ),
        body: const TabBarView(
          children: [
            Center(child: Text('Current IPOs', style: TextStyle(color: AppColors.textSecondary))),
            Center(child: Text('Listed IPOs', style: TextStyle(color: AppColors.textSecondary))),
          ],
        ),
      ),
    );
  }
}
