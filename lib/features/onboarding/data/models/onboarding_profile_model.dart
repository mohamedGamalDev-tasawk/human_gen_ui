import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/entities/onboarding_profile.dart';

/// Firestore-aware model extending [OnboardingProfile].
/// Knows how to serialize to/from Firestore documents.
class OnboardingProfileModel extends OnboardingProfile {
  const OnboardingProfileModel({
    required super.primaryGoal,
    required super.goalCategory,
    super.currentHabits,
    required super.availableDays,
    required super.difficultyPreference,
    required super.onboardingStatus,
    super.skippedFields,
    super.completedAt,
  });

  /// Constructs a model from a Firestore document snapshot.
  factory OnboardingProfileModel.fromFirestore(
    Map<String, dynamic> data,
  ) {
    return OnboardingProfileModel(
      primaryGoal: data['primary_goal'] as String? ?? '',
      goalCategory: data['goal_category'] as String? ?? 'consistency',
      currentHabits: data['current_habits'] as String?,
      availableDays: List<String>.from(data['available_days'] as List? ?? []),
      difficultyPreference:
          data['difficulty_preference'] as String? ?? 'easy',
      onboardingStatus:
          data['onboarding_status'] as String? ?? 'in_progress',
      skippedFields:
          List<String>.from(data['skipped_fields'] as List? ?? []),
      completedAt: data['completed_at'] != null
          ? (data['completed_at'] as Timestamp).toDate()
          : null,
    );
  }

  /// Serializes to a Firestore-compatible map.
  Map<String, dynamic> toFirestore() => {
        'primary_goal': primaryGoal,
        'goal_category': goalCategory,
        'current_habits': currentHabits,
        'available_days': availableDays,
        'difficulty_preference': difficultyPreference,
        'onboarding_status': onboardingStatus,
        'skipped_fields': skippedFields,
        'completed_at':
            completedAt != null ? Timestamp.fromDate(completedAt!) : null,
      };

  /// Constructs from a domain entity (for converting after updates).
  factory OnboardingProfileModel.fromEntity(OnboardingProfile entity) =>
      OnboardingProfileModel(
        primaryGoal: entity.primaryGoal,
        goalCategory: entity.goalCategory,
        currentHabits: entity.currentHabits,
        availableDays: entity.availableDays,
        difficultyPreference: entity.difficultyPreference,
        onboardingStatus: entity.onboardingStatus,
        skippedFields: entity.skippedFields,
        completedAt: entity.completedAt,
      );
}
