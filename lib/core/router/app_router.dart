import 'package:go_router/go_router.dart';

import '../../features/auth/presentation/bloc/auth_bloc.dart';
import '../../features/auth/presentation/bloc/auth_state.dart';
import '../../features/auth/presentation/pages/email_auth_page.dart';
import '../../features/auth/presentation/pages/password_reset_confirm_page.dart';
import '../../features/auth/presentation/pages/splash_page.dart';
import '../../features/auth/presentation/pages/welcome_page.dart';
import '../../features/habit_plan/presentation/pages/habit_plan_page.dart';
import '../../features/habits/presentation/pages/habit_list_page.dart';
import '../../features/onboarding/presentation/bloc/onboarding_bloc.dart';
import '../../features/onboarding/presentation/bloc/onboarding_state.dart';
import '../../features/onboarding/presentation/pages/onboarding_page.dart';
import '../utils/go_router_refresh_stream.dart';
import '../utils/stream_merge.dart';
import 'app_routes.dart';
import 'main_scaffold.dart';

/// Creates the application router with dynamic authentication redirects.
GoRouter createRouter({
  required AuthBloc authBloc,
  required OnboardingBloc onboardingBloc,
}) => GoRouter(
  initialLocation: AppRoutes.splash,
  debugLogDiagnostics: true,
  refreshListenable: GoRouterRefreshStream(
    mergeStreams([authBloc.stream, onboardingBloc.stream]),
  ),
  redirect: (context, state) {
    final isAuthenticated = authBloc.state is AuthAuthenticated;
    final onboardingCompleted = onboardingBloc.state is OnboardingCompleted;
    final onAuthRoute =
        state.matchedLocation.startsWith('/login') ||
        state.matchedLocation == AppRoutes.splash;
    final onOnboardingRoute = state.matchedLocation == AppRoutes.onboarding;

    if (!isAuthenticated && !onAuthRoute) return AppRoutes.login;
    if (isAuthenticated && onAuthRoute && !onboardingCompleted) {
      return AppRoutes.onboarding;
    }
    if (isAuthenticated && onAuthRoute && onboardingCompleted) {
      return AppRoutes.home;
    }
    if (isAuthenticated && onOnboardingRoute && onboardingCompleted) {
      return AppRoutes.home;
    }
    return null;
  },
  routes: [
    GoRoute(path: AppRoutes.splash, builder: (_, __) => const SplashPage()),
    GoRoute(
      path: AppRoutes.login,
      builder: (_, __) => const WelcomePage(),
      routes: [
        GoRoute(
          path: 'email',
          builder: (_, s) {
            final modeStr = s.uri.queryParameters['mode'] ?? 'signIn';
            final mode = modeStr == 'signUp'
                ? AuthMode.signUp
                : AuthMode.signIn;
            return EmailAuthPage(mode: mode);
          },
        ),
        GoRoute(
          path: 'reset-confirm',
          builder: (_, __) => const PasswordResetConfirmPage(),
        ),
      ],
    ),
    GoRoute(
      path: AppRoutes.onboarding,
      builder: (_, __) => const OnboardingPage(),
    ),
    GoRoute(
      path: AppRoutes.habitPlan,
      builder: (_, __) => const HabitPlanPage(),
    ),

    // Main shell — persistent bottom nav.
    StatefulShellRoute.indexedStack(
      builder: (context, state, shell) => MainScaffold(navigationShell: shell),
      branches: [
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: AppRoutes.home,
              builder: (_, __) => const HabitListPage(),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: AppRoutes.settings,
              builder: (_, __) => const SettingsPage(),
            ),
          ],
        ),
      ],
    ),
  ],
);
