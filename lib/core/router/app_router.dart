import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/splash/splash_screen.dart';
import '../../features/auth/login_screen.dart';
import '../../features/auth/otp_screen.dart';
import '../../features/home/home_shell.dart';
import '../../features/admin/admin_home_screen.dart';
import 'auth_state.dart';

/// Ports the Navigation Component graph (MainActivity + fragments,git
/// AdminMainActivity + admin fragments) to go_router's declarative routes.
final appRouterProvider = Provider<GoRouter>((ref) {
  final auth = ref.watch(authControllerProvider);

  return GoRouter(
    initialLocation: '/login',
    redirect: (context, state) {
      final loggingIn = state.matchedLocation == '/login' ||
          state.matchedLocation == '/otp' ||
          state.matchedLocation == '/splash';

      if (!auth.isLoggedIn && !loggingIn) return '/login';
      if (auth.isLoggedIn && loggingIn && state.matchedLocation != '/splash') {
        return auth.isAdmin ? '/admin' : '/home';
      }
      return null;
    },
    routes: [
      GoRoute(path: '/splash', builder: (_, __) => const SplashScreen()),
      GoRoute(path: '/login', builder: (_, __) => const LoginScreen()),
      GoRoute(
        path: '/otp',
        builder: (_, state) {
          final data = state.extra as Map<String, dynamic>? ?? {};
          return OtpScreen(
            phoneNumber: data['phone'] ?? '',
            name: data['name'] ?? '',
            verificationId: data['verificationId'] ?? '',
          );
        },
      ),
      GoRoute(path: '/home', builder: (_, __) => const HomeShell()),
      GoRoute(path: '/admin', builder: (_, __) => const HomeShell()),
    ],
  );
});
