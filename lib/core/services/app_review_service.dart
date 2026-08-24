import 'package:flutter/foundation.dart';
import 'package:in_app_review/in_app_review.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user_model.dart';

class AppReviewService {
  AppReviewService._internal();
  static final AppReviewService instance = AppReviewService._internal();

  final InAppReview _inAppReview = InAppReview.instance;
  static const String _kReviewRequestedKey = 'review_requested_v1';

  /// Automatically requests a review if the user has been registered for more than 3 days.
  Future<void> checkAndRequestReview(UserModel? user) async {
    if (kIsWeb) return;
    if (user == null || user.createdAt == null) return;

    final prefs = await SharedPreferences.getInstance();
    final alreadyRequested = prefs.getBool(_kReviewRequestedKey) ?? false;

    if (alreadyRequested) return;

    final daysSinceCreation = DateTime.now().difference(user.createdAt!).inDays;

    if (daysSinceCreation >= 3) {
      if (await _inAppReview.isAvailable()) {
        await _inAppReview.requestReview();
        await prefs.setBool(_kReviewRequestedKey, true);
      }
    }
  }

  /// Manually opens the store listing for the user to write a review.
  Future<void> requestReviewManual() async {
    if (kIsWeb) return;
    if (await _inAppReview.isAvailable()) {
      await _inAppReview.openStoreListing(
          // Replace with your actual app package name if needed,
          // though the plugin usually detects it.
          // appStoreId: '...',
          );
    }
  }
}
