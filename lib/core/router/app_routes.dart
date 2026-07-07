/// Route path constants.
///
/// Use these everywhere instead of raw strings to prevent typos and enable
/// IDE-level navigation to each route.
abstract final class AppRoutes {
  // --- Auth ---
  static const String splash = '/';
  static const String login = '/login';
  static const String emailAuth = '/login/email';
  static const String resetConfirm = '/login/reset-confirm';

  // --- Onboarding (GenUI) ---
  static const String onboarding = '/onboarding';

  // --- Habit plan (GenUI) ---
  static const String habitPlan = '/habit-plan';

  // --- Main shell ---
  static const String home = '/home';
  static const String editHabit = '/home/habits/:id/edit';
  static const String settings = '/settings';
}
