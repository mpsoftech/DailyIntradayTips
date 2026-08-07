import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/login_screen.dart';
import '../../features/auth/otp_screen.dart';
import '../../features/home/home_shell.dart';
import 'auth_state.dart';

/// Ports the Navigation Component graph (MainActivity + fragments,git
/// AdminMainActivity + admin fragments) to go_router's declarative routes.
final appRouterProvider = Provider<GoRouter>((ref) {
  final auth = ref.watch(authControllerProvider);

  return GoRouter(
    initialLocation: '/home',
    redirect: (context, state) {
      if (!auth.isInitialized) return null;

      final loggingIn =
          state.matchedLocation == '/login' || state.matchedLocation == '/otp';

      if (!auth.isLoggedIn && !loggingIn) return '/login';
      if (auth.isLoggedIn && loggingIn) {
        return auth.isAdmin ? '/admin' : '/home';
      }
      return null;
    },
    routes: [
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
