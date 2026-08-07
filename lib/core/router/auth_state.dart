import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../network/api_client.dart';
import '../services/notification_service.dart';

/// Ports the login-state portion of `PreferenceManager.kt` +
/// `AuthViewModel.kt`. Extend this with real Firebase Auth phone/OTP
/// verification (see `Auth.kt`, `OtpVerifyActivity.kt`).
class AuthState {
  const AuthState({
    required this.isLoggedIn,
    required this.isAdmin,
    this.isInitialized = false,
    this.uid,
  });

  final bool isLoggedIn;
  final bool isAdmin;
  final bool isInitialized;
  final String? uid;

  AuthState copyWith({
    bool? isLoggedIn,
    bool? isAdmin,
    bool? isInitialized,
    String? uid,
  }) =>
      AuthState(
        isLoggedIn: isLoggedIn ?? this.isLoggedIn,
        isAdmin: isAdmin ?? this.isAdmin,
        isInitialized: isInitialized ?? this.isInitialized,
        uid: uid ?? this.uid,
      );
}

class AuthController extends StateNotifier<AuthState> {
  AuthController() : super(const AuthState(isLoggedIn: false, isAdmin: false)) {
    _restore();
  }

  static const _kLoggedIn = 'is_logged_in';
  static const _kAdmin = 'admin_login';

  Future<void> _restore() async {
    final prefs = await SharedPreferences.getInstance();
    final user = FirebaseAuth.instance.currentUser;
    final isAdmin = prefs.getBool(_kAdmin) ?? false;

    if (isAdmin) {
      NotificationService.instance.subscribeToTopic('admin');
    } else {
      NotificationService.instance.unsubscribeFromTopic('admin');
    }

    if (user != null) {
      ApiClient.instance.updateUserLastActive(user.uid);
    }

    state = AuthState(
      isLoggedIn: (prefs.getBool(_kLoggedIn) ?? false) || user != null,
      isAdmin: isAdmin,
      isInitialized: true,
      uid: user?.uid,
    );
  }

  Future<void> login({bool isAdmin = false}) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_kLoggedIn, true);
    await prefs.setBool(_kAdmin, isAdmin);

    if (isAdmin) {
      NotificationService.instance.subscribeToTopic('admin');
    } else {
      NotificationService.instance.unsubscribeFromTopic('admin');
    }

    final user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      ApiClient.instance.updateUserLastActive(user.uid);
    }
    state = AuthState(isLoggedIn: true, isAdmin: isAdmin, uid: user?.uid);
  }

  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear(); // Wipe all local data (auth, counts, cache)
    NotificationService.instance.unsubscribeFromTopic('admin');
    await FirebaseAuth.instance.signOut();
    state = const AuthState(
      isLoggedIn: false,
      isAdmin: false,
      isInitialized: true,
      uid: null,
    );
  }
}

final authControllerProvider =
    StateNotifierProvider<AuthController, AuthState>((ref) => AuthController());
