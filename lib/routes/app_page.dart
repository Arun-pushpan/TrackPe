import 'dart:async';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:trackpe/routes/app_routes.dart';
import 'package:trackpe/viewmodels/auth/auth_bloc.dart';
import 'package:trackpe/viewmodels/auth/auth_state.dart';
import 'package:trackpe/views/auth/auth_wrapper.dart';
import 'package:trackpe/views/dashboard/dashboard_screen.dart';
import 'package:trackpe/views/onboarding/onboarding_screen.dart';
import 'package:trackpe/views/splash/splash.dart';

class GoRouterRefreshStream extends ChangeNotifier {
  late final StreamSubscription<dynamic> _subscription;

  GoRouterRefreshStream(Stream<dynamic> stream) {
    notifyListeners();
    _subscription = stream.asBroadcastStream().listen(
      (dynamic _) => notifyListeners(),
    );
  }

  @override
  void dispose() {
    _subscription.cancel();
    super.dispose();
  }
}

class AppPages {
  static GoRouter getRouter(AuthBloc authBloc) {
    return GoRouter(
      initialLocation: '/splash',
      refreshListenable: GoRouterRefreshStream(authBloc.stream),
      redirect: (context, state) {
        final authState = authBloc.state;
        final matchedLocation = state.matchedLocation;

        if (authState is AuthInitial) {
          if (matchedLocation != '/splash') return '/splash';
        } else if (authState is AuthOnboardingRequired) {
          if (matchedLocation != '/onboarding') return '/onboarding';
        } else if (authState is AuthPhoneInputRequired ||
            authState is AuthOtpVerificationRequired ||
            authState is AuthNicknameRequired) {
          if (matchedLocation != '/auth') return '/auth';
        } else if (authState is Authenticated) {
          if (matchedLocation == '/splash' ||
              matchedLocation == '/onboarding' ||
              matchedLocation == '/auth') {
            return '/dashboard';
          }
        }
        return null;
      },
      routes: [
        GoRoute(
          path: '/splash',
          name: AppRoutes.splash,
          builder: (context, state) => const SplashView(),
        ),
        GoRoute(
          path: '/onboarding',
          name: AppRoutes.onboarding,
          builder: (context, state) => const OnboardingScreen(),
        ),
        GoRoute(
          path: '/auth',
          name: AppRoutes.auth,
          builder: (context, state) => const AuthWrapper(),
        ),
        GoRoute(
          path: '/dashboard',
          name: AppRoutes.dashboard,
          builder: (context, state) => const DashboardScreen(),
        ),
      ],
    );
  }
}
