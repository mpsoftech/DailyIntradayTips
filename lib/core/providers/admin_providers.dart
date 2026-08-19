import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart'
    show AsyncValue, StreamProvider;
import 'package:flutter_riverpod/legacy.dart';
import '../network/api_client.dart';

final adminNotificationsCountProvider = StreamProvider<int>((ref) {
  return ApiClient.instance
      .doc('AdminStats/notifications')
      .snapshots()
      .map((snapshot) {
    if (snapshot.exists && snapshot.data() != null) {
      final data = snapshot.data() as Map<String, dynamic>;
      return (data['newUsersCount'] ?? 0) as int;
    }
    return 0;
  });
});

class AdminStatsNotifier extends StateNotifier<AsyncValue<void>> {
  AdminStatsNotifier() : super(const AsyncValue.data(null));

  Future<void> resetNewUserCount() async {
    state = const AsyncValue.loading();
    try {
      await ApiClient.instance.doc('AdminStats/notifications').set({
        'newUsersCount': 0,
        'resetAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
      state = const AsyncValue.data(null);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }
}

final adminStatsProvider =
    StateNotifierProvider<AdminStatsNotifier, AsyncValue<void>>((ref) {
  return AdminStatsNotifier();
});
