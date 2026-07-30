import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/network/api_client.dart';
import '../../core/models/membership_request.dart';
import '../../core/router/auth_state.dart';

final pendingMembershipRequestProvider =
    StreamProvider<MembershipRequest?>((ref) {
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
