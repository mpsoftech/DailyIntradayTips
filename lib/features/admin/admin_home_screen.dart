import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';

/// Ports `AdminMainActivity.kt` + Admin* fragments (AllIpo, Announcement,
/// CurrentIpo, EquityTips, IPO, ListedIpo, SpecialTipsChat, Setting).
/// Gate this route behind AuthState.isAdmin (see app_router.dart).
class AdminHomeScreen extends StatelessWidget {
  const AdminHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgDark,
      appBar: AppBar(title: const Text('Admin')),
      body: const Center(
        child: Text(
          'Admin panel\nTODO: port Admin* fragments\n(Announcements, IPO mgmt, Equity tips, Special chat, Settings)',
          textAlign: TextAlign.center,
          style: TextStyle(color: AppColors.textSecondary),
        ),
      ),
    );
  }
}
