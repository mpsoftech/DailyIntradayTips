import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/network/api_client.dart';
import '../../core/models/membership_request.dart';
import '../../core/router/auth_state.dart';

final pendingMembershipRequestProvider = StreamProvider<MembershipRequest?>((
  ref,
) {
  final auth = ref.watch(authControllerProvider);
  if (!auth.isLoggedIn || auth.uid == null) return Stream.value(null);

  return ApiClient.instance
      .collection('MembershipRequests')
      .where('uid', isEqualTo: auth.uid)
      .where('status', isEqualTo: 'pending')
      .snapshots()
      .map((snapshot) {
        if (snapshot.docs.isNotEmpty) {
          return MembershipRequest.fromFirestore(snapshot.docs.first);
        }
        return null;
      });
});

final userSubscriptionProvider = StreamProvider<Map<String, dynamic>?>((ref) {
  final auth = ref.watch(authControllerProvider);
  if (!auth.isLoggedIn || auth.uid == null) return Stream.value(null);

  return ApiClient.instance
      .collection('Subscriptions')
      .where('userId', isEqualTo: auth.uid)
      .snapshots()
      .map((snapshot) {
        if (snapshot.docs.isNotEmpty) {
          // Find the most recent active or created subscription
          final docs = snapshot.docs
              .map((d) => d.data() as Map<String, dynamic>)
              .toList();
          docs.sort(
            (a, b) =>
                (b['updatedAt'] as Timestamp?)?.compareTo(
                  a['updatedAt'] as Timestamp? ?? Timestamp.now(),
                ) ??
                0,
          );
          return docs.first;
        }
        return null;
      });
});
