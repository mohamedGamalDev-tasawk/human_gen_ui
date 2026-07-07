import 'package:go_router/go_router.dart';

import '../../features/auth/presentation/pages/login_page.dart';
import '../../features/auth/presentation/pages/splash_page.dart';
import '../../features/habit_plan/presentation/pages/habit_plan_page.dart';
import '../../features/habits/presentation/pages/habit_list_page.dart';
import '../../features/onboarding/presentation/pages/onboarding_page.dart';
import 'app_routes.dart';
import 'main_scaffold.dart';

/// Application router.
///
/// Auth redirect logic is intentionally left as a stub here — feature 1.1
/// will wire [GoRouterRefreshStream] + [AuthBloc] and implement the full
/// redirect guard.
///
/// Route hierarchy:
/// ```
/// /                → SplashPage
/// /login           → LoginPage
/// /onboarding      → OnboardingPage
/// /habit-plan      → HabitPlanPage
/// /home            → HabitListPage   (inside MainScaffold shell)
/// /settings        → SettingsPage    (inside MainScaffold shell)
/// ```
final GoRouter appRouter = GoRouter(
  initialLocation: AppRoutes.splash,
  debugLogDiagnostics: true,
  // TODO(feature-1.1): add refreshListenable + redirect for auth guard.
  routes: [
    GoRoute(
      path: AppRoutes.splash,
      builder: (_, __) => const SplashPage(),
    ),
    GoRoute(
      path: AppRoutes.login,
      builder: (_, __) => const LoginPage(),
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
      builder: (context, state, shell) =>
          MainScaffold(navigationShell: shell),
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
