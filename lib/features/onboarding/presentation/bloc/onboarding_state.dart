import 'package:equatable/equatable.dart';
import 'package:google_generative_ai/google_generative_ai.dart';
import '../../domain/entities/onboarding_message.dart';
import '../../domain/entities/onboarding_profile.dart';

sealed class OnboardingState extends Equatable {
  @override
  List<Object?> get props => [];
}

/// Initial state before [OnboardingStarted] is dispatched.
final class OnboardingInitial extends OnboardingState {}

/// Profile is being loaded from Firestore or AI is responding.
final class OnboardingLoading extends OnboardingState {}

/// Onboarding conversation is active.
/// [messages] drives the chat list in the UI.
/// [profile] is the partially-filled profile (updated incrementally).
/// [history] is the raw [Content] list passed back to the AI on each turn.
final class OnboardingInProgress extends OnboardingState {
  final List<OnboardingMessage> messages;
  final OnboardingProfile profile;
  final List<Content> history;

  OnboardingInProgress({
    required this.messages,
    required this.profile,
    required this.history,
  });

  OnboardingInProgress copyWith({
    List<OnboardingMessage>? messages,
    OnboardingProfile? profile,
    List<Content>? history,
  }) =>
      OnboardingInProgress(
        messages: messages ?? this.messages,
        profile: profile ?? this.profile,
        history: history ?? this.history,
      );

  @override
  List<Object?> get props => [messages, profile, history];
}

/// An AI call failed. The user can retry.
final class OnboardingError extends OnboardingState {
  final String message;
  final List<OnboardingMessage> messages;
  OnboardingError({required this.message, required this.messages});

  @override
  List<Object?> get props => [message, messages];
}

/// All four questions answered + user confirmed the summary.
/// Router redirect detects this state and navigates to feature 1.3.
final class OnboardingCompleted extends OnboardingState {
  final OnboardingProfile profile;
  OnboardingCompleted(this.profile);

  @override
  List<Object?> get props => [profile];
}
