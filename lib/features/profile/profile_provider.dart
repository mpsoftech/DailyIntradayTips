import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/models/user_model.dart';
import '../../core/router/auth_state.dart';

final userProvider = StreamProvider<UserModel?>((ref) {
  final authState = ref.watch(authControllerProvider);

  if (!authState.isLoggedIn || authState.uid == null) {
    return Stream.value(null);
  }

  return FirebaseFirestore.instance
      .collection('Users')
      .doc(authState.uid)
      .snapshots()
      .map((snapshot) {
    if (snapshot.exists && snapshot.data() != null) {
      return UserModel.fromJson(snapshot.data()!);
    }
    return null;
  });
});
