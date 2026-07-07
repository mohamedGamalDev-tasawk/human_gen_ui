sealed class OnboardingEvent {}

/// Dispatched on app start. Loads existing profile from Firestore
/// (to support mid-flow resume) and sends the first agent message.
final class OnboardingStarted extends OnboardingEvent {
  final String uid;
  OnboardingStarted(this.uid);
}

/// Dispatched when the user sends a free-text message.
final class OnboardingUserMessageSent extends OnboardingEvent {
  final String message;
  OnboardingUserMessageSent(this.message);
}

/// Dispatched when the user taps a chip selection and the chip auto-submits.
/// [values] contains one item for single-select, multiple for multi-select.
final class OnboardingChipSelected extends OnboardingEvent {
  final List<String> values;
  OnboardingChipSelected(this.values);
}

/// Dispatched when the user taps the Skip button on a skippable widget.
final class OnboardingQuestionSkipped extends OnboardingEvent {}

/// Dispatched when the user confirms the summary.
final class OnboardingConfirmed extends OnboardingEvent {}

/// Dispatched when the user wants to correct something in the summary.
/// [correction] is their free-text correction message.
final class OnboardingCorrected extends OnboardingEvent {
  final String correction;
  OnboardingCorrected(this.correction);
}
