import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/network/api_client.dart';
import '../../core/models/user_model.dart';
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
