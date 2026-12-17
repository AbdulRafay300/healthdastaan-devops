import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:healthdastaan/core/network/dio_client.dart';
import 'package:healthdastaan/features/auth/application/auth_controller.dart';
import 'package:healthdastaan/features/auth/domain/auth_state.dart';

/// Notifier triggering GoRouter refresh whenever [AuthState] changes.
class AuthRouterNotifier extends ChangeNotifier {
  AuthRouterNotifier(this._ref) {
    _ref
      ..listen<AuthState>(authControllerProvider, (previous, next) {
        if (next is! Authenticated ||
            (previous is Authenticated && previous.user.id != next.user.id)) {
          _deferredUser = null;
          if (_ref.read(profileActionProvider) != null) {
            _ref.read(profileActionProvider.notifier).clear();
          }
        }
        notifyListeners();
      })
      ..listen(profileActionProvider, (_, _) => notifyListeners());
  }

  final Ref _ref;
  String? _deferredUser;

  void continueLater() {
    final auth = _ref.read(authControllerProvider);
    if (auth is Authenticated) _deferredUser = auth.user.id;
    _ref.read(profileActionProvider.notifier).clear();
  }

  /// Global GoRouter redirect callback enforcing authentication guard rules.
  String? redirect(BuildContext context, GoRouterState state) {
    final authState = _ref.read(authControllerProvider);
    final location = state.matchedLocation;

    final isSplash = location == '/splash';
    final isOnboarding = location == '/onboarding';
    final isAuthRoute = location.startsWith('/auth/');
    final isPublicRoute = isSplash || isOnboarding || isAuthRoute;

    // 1. Initial State: Allow Splash screen to complete initial session check
    if (authState is AuthInitial) {
      return isSplash ? null : '/splash';
    }

    final isAuthenticated = authState is Authenticated;

    // 2. Unauthenticated User: Prevent access to protected internal routes
    if (!isAuthenticated) {
      if (!isPublicRoute) {
        return '/auth/login';
      }
      return null;
    }

    const remediationPaths = {
      '/profile/complete',
      '/profile/contact-verification',
      '/profile',
      '/profile/change-requests',
      '/phr/profile',
      '/phr/documents/upload',
      '/doctor/fees',
    };
    if (!isPublicRoute &&
        !remediationPaths.contains(location) &&
        (_ref.read(profileActionProvider) != null ||
            (authState.user.profileStatus == 'incomplete' &&
                _deferredUser != authState.user.id))) {
      return '/profile/complete';
    }

    // 3. Authenticated User: Prevent access to public auth/onboarding/splash screens
    if (isAuthenticated) {
      if (isSplash ||
          isOnboarding ||
          location == '/auth/login' ||
          location == '/auth/register') {
        return '/home';
      }
      return null;
    }

    return null;
  }
}

/// Provider for [AuthRouterNotifier].
final authRouterNotifierProvider = Provider<AuthRouterNotifier>((ref) {
  return AuthRouterNotifier(ref);
});
