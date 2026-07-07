import 'package:equatable/equatable.dart';

/// Represents the structured output of the conversational onboarding flow.
/// Pure Dart — no Firebase imports.
class OnboardingProfile extends Equatable {
  final String primaryGoal;
  final String goalCategory;
  final String? currentHabits;
  final List<String> availableDays;
  final String difficultyPreference;
  final String onboardingStatus;
  final List<String> skippedFields;
  final DateTime? completedAt;

  const OnboardingProfile({
    required this.primaryGoal,
    required this.goalCategory,
    this.currentHabits,
    required this.availableDays,
    required this.difficultyPreference,
    required this.onboardingStatus,
    this.skippedFields = const [],
    this.completedAt,
  });

  /// Returns a copy with the given fields replaced.
  OnboardingProfile copyWith({
    String? primaryGoal,
    String? goalCategory,
    String? currentHabits,
    List<String>? availableDays,
    String? difficultyPreference,
    String? onboardingStatus,
    List<String>? skippedFields,
    DateTime? completedAt,
  }) =>
      OnboardingProfile(
        primaryGoal: primaryGoal ?? this.primaryGoal,
        goalCategory: goalCategory ?? this.goalCategory,
        currentHabits: currentHabits ?? this.currentHabits,
        availableDays: availableDays ?? this.availableDays,
        difficultyPreference: difficultyPreference ?? this.difficultyPreference,
        onboardingStatus: onboardingStatus ?? this.onboardingStatus,
        skippedFields: skippedFields ?? this.skippedFields,
        completedAt: completedAt ?? this.completedAt,
      );

  /// Sensible defaults used when the user skips everything.
  static const OnboardingProfile defaults = OnboardingProfile(
    primaryGoal: '',
    goalCategory: 'consistency',
    availableDays: [],
    difficultyPreference: 'easy',
    onboardingStatus: 'in_progress',
  );

  @override
  List<Object?> get props => [
        primaryGoal,
        goalCategory,
        currentHabits,
        availableDays,
        difficultyPreference,
        onboardingStatus,
        skippedFields,
        completedAt,
      ];
}
