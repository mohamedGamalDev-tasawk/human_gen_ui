
/// All events that [HabitPlanBloc] responds to.
sealed class HabitPlanEvent {}

/// Dispatched from [HabitPlanPage.initState] once the user is authenticated.
///
/// Triggers AI plan generation from the stored onboarding profile.
final class HabitPlanGenerationStarted extends HabitPlanEvent {
  /// The authenticated user's UID.
  final String uid;

  HabitPlanGenerationStarted(this.uid);
}

/// Dispatched when the user taps Accept on a proposal card.
final class HabitPlanAccepted extends HabitPlanEvent {
  final String proposalTempId;

  HabitPlanAccepted(this.proposalTempId);
}

/// Dispatched when the user edits cadence / difficulty / target time via the
/// inline dropdown form. This is a **client-side-only** update — no AI call.
final class HabitPlanAdjusted extends HabitPlanEvent {
  final String proposalTempId;
  final String? cadence;
  final List<String>? customDays;
  final String? difficulty;
  final String? targetTime;

  HabitPlanAdjusted({
    required this.proposalTempId,
    this.cadence,
    this.customDays,
    this.difficulty,
    this.targetTime,
  });
}

/// Dispatched when the user submits a free-text change request in the Adjust
/// sheet that the UI cannot directly parse (e.g. "make it every other day").
///
/// This triggers a full AI re-generation of that one card only.
final class HabitPlanFreeTextAdjustRequested extends HabitPlanEvent {
  final String proposalTempId;
  final String freeText;

  HabitPlanFreeTextAdjustRequested({
    required this.proposalTempId,
    required this.freeText,
  });
}

/// Dispatched when the user taps Skip on a proposal card.
final class HabitPlanSkipped extends HabitPlanEvent {
  final String proposalTempId;

  HabitPlanSkipped(this.proposalTempId);
}

/// Dispatched when the user taps "Continue to your plan" after accepting
/// at least one habit. The router listens to [HabitPlanNavigateToHome]
/// and redirects to home.
final class HabitPlanContinueToHome extends HabitPlanEvent {}
