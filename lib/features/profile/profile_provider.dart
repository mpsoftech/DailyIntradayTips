import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rxdart/rxdart.dart';
import '../../core/network/api_client.dart';
import '../../core/models/user_model.dart';
import '../../core/models/payment_record.dart';
import '../../core/router/auth_state.dart';

final userProvider = StreamProvider<UserModel?>((ref) {
  final authState = ref.watch(authControllerProvider);

  if (!authState.isLoggedIn || authState.uid == null) {
    return Stream.value(null);
  }

  return ApiClient.instance
      .collection('Users')
      .doc(authState.uid)
      .snapshots()
      .map((snapshot) {
    if (snapshot.exists && snapshot.data() != null) {
      return UserModel.fromJson(snapshot.data() as Map<String, dynamic>);
    }
    return null;
  });
});

final paymentHistoryProvider = StreamProvider<List<PaymentRecord>>((ref) {
  final authState = ref.watch(authControllerProvider);

  if (!authState.isLoggedIn || authState.uid == null) {
    return Stream.value([]);
  }

  final manualStream = ApiClient.instance
      .collection('MembershipRequests')
      .where('uid', isEqualTo: authState.uid)
      .snapshots()
      .map((snapshot) => snapshot.docs
          .map((doc) => PaymentRecord.fromMembershipRequest(
              doc.data() as Map<String, dynamic>, doc.id))
          .toList());

  final razorpayStream = ApiClient.instance
      .collection('Payments')
      .where('userId', isEqualTo: authState.uid)
      .snapshots()
      .map((snapshot) => snapshot.docs
          .map((doc) => PaymentRecord.fromRazorpayPayment(
              doc.data() as Map<String, dynamic>, doc.id))
          .toList());

  return CombineLatestStream.combine2(
    manualStream,
    razorpayStream,
    (List<PaymentRecord> manual, List<PaymentRecord> razorpay) {
      final combined = [...manual, ...razorpay];
      combined.sort((a, b) => b.timestamp.compareTo(a.timestamp));
      return combined;
    },
  );
});
