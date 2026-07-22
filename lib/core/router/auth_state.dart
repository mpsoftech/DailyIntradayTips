import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Ports the login-state portion of `PreferenceManager.kt` +
/// `AuthViewModel.kt`. Extend this with real Firebase Auth phone/OTP
/// verification (see `Auth.kt`, `OtpVerifyActivity.kt`).
class AuthState {
  const AuthState({required this.isLoggedIn, required this.isAdmin});

  final bool isLoggedIn;
  final bool isAdmin;

  AuthState copyWith({bool? isLoggedIn, bool? isAdmin}) => AuthState(
        isLoggedIn: isLoggedIn ?? this.isLoggedIn,
        isAdmin: isAdmin ?? this.isAdmin,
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
    state = AuthState(
      isLoggedIn: prefs.getBool(_kLoggedIn) ?? false,
      isAdmin: prefs.getBool(_kAdmin) ?? false,
    );
  }

  Future<void> login({bool isAdmin = false}) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_kLoggedIn, true);
    await prefs.setBool(_kAdmin, isAdmin);
    state = AuthState(isLoggedIn: true, isAdmin: isAdmin);
  }

  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_kLoggedIn, false);
    state = state.copyWith(isLoggedIn: false, isAdmin: false);
  }
}

final authControllerProvider =
    StateNotifierProvider<AuthController, AuthState>((ref) => AuthController());
