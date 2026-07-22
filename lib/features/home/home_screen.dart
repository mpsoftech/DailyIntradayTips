import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';

/// Ports `HomeFragment.kt` + `HomeAdapter.kt` — news carousel, latest
/// free tips preview, rewards banner. Wire to ApiClient.getTips()/getAppNews().
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgDark,
      appBar: AppBar(title: const Text('DIT')),
      body: const _PlaceholderBody(feature: 'Home feed (news + tips preview)'),
    );
  }
}

class _PlaceholderBody extends StatelessWidget {
  const _PlaceholderBody({required this.feature});
  final String feature;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Text(
          '$feature\n\nTODO: build UI + wire to ApiClient',
          textAlign: TextAlign.center,
          style: const TextStyle(color: AppColors.textSecondary),
        ),
      ),
    );
  }
}
