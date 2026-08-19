import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:share_plus/share_plus.dart';
import '../../core/network/api_client.dart';
import '../profile/profile_provider.dart';

class RewardState {
  final Duration nextSpinAvailableIn;
  final bool canCollectDaily;
  final bool isSpinning;

  RewardState({
    this.nextSpinAvailableIn = Duration.zero,
    this.canCollectDaily = false,
    this.isSpinning = false,
  });

  RewardState copyWith({
    Duration? nextSpinAvailableIn,
    bool? canCollectDaily,
    bool? isSpinning,
  }) {
    return RewardState(
      nextSpinAvailableIn: nextSpinAvailableIn ?? this.nextSpinAvailableIn,
      canCollectDaily: canCollectDaily ?? this.canCollectDaily,
      isSpinning: isSpinning ?? this.isSpinning,
    );
  }
}

class RewardNotifier extends StateNotifier<RewardState> {
  final Ref _ref;
  Timer? _timer;

  RewardNotifier(this._ref) : super(RewardState()) {
    _init();
  }

  void _init() {
    _updateStatus();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      _updateStatus();
    });
  }

  void _updateStatus() {
    final user = _ref.read(userProvider).value;
    if (user == null) return;

    final now = DateTime.now();

    // Spin eligibility (24 hours)
    Duration nextSpin = Duration.zero;
    if (user.lastSpinAt != null) {
      final diff = now.difference(user.lastSpinAt!);
      if (diff < const Duration(hours: 24)) {
        nextSpin = const Duration(hours: 24) - diff;
      }
    }

    // Daily reward eligibility (once per calendar day)
    bool dailyEligible = true;
    if (user.lastDailyRewardAt != null) {
      final last = user.lastDailyRewardAt!;
      if (last.year == now.year &&
          last.month == now.month &&
          last.day == now.day) {
        dailyEligible = false;
      }
    }

    state = state.copyWith(
      nextSpinAvailableIn: nextSpin,
      canCollectDaily: dailyEligible,
    );
  }

  Future<void> collectDailyReward() async {
    final user = _ref.read(userProvider).value;
    if (user == null || !state.canCollectDaily) return;

    try {
      await ApiClient.instance.updateUserCoins(user.uid, 10, updateDaily: true);
      // userProvider will auto-refresh due to Firestore listener
    } catch (e) {
      print('Error collecting daily reward: $e');
    }
  }

  Future<void> updateCoinsAfterSpin(int amount) async {
    final user = _ref.read(userProvider).value;
    if (user == null) return;

    try {
      await ApiClient.instance
          .updateUserCoins(user.uid, amount, updateSpin: true);
    } catch (e) {
      print('Error updating coins after spin: $e');
    }
  }

  Future<void> shareReferralLink() async {
    const String appLink =
        'https://play.google.com/store/apps/details?id=com.mpcreativesoftware.dit';
    const String message =
        'Hey! I\'m using Daily Intraday Tips to get expert stock market advice. Join me and let\'s grow our wealth together! Download here: $appLink';

    try {
      final result = await Share.share(message);

      // If the user actually shared (status success)
      if (result.status == ShareResultStatus.success) {
        final user = _ref.read(userProvider).value;
        if (user != null) {
          await ApiClient.instance.updateUserCoins(user.uid, 20);
          // Reward logic: You could also track referrals in a separate collection if needed
        }
      }
    } catch (e) {
      print('Error sharing: $e');
    }
  }

  void setSpinning(bool value) {
    state = state.copyWith(isSpinning: value);
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}

final rewardProvider =
    StateNotifierProvider<RewardNotifier, RewardState>((ref) {
  return RewardNotifier(ref);
});
