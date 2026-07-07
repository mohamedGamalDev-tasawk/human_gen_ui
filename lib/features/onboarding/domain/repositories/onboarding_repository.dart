import 'package:fpdart/fpdart.dart';
import '../../../../core/error/failures.dart';
import '../entities/onboarding_profile.dart';

abstract interface class OnboardingRepository {
  /// Loads the current onboarding profile for [uid].
  /// Returns null (Right(null)) if no profile exists yet.
  Future<Either<FirestoreFailure, OnboardingProfile?>> getProfile(String uid);

  /// Writes the entire profile document (creates or overwrites).
  Future<Either<FirestoreFailure, Unit>> saveProfile({
    required String uid,
    required OnboardingProfile profile,
  });

  /// Partially updates specific fields without overwriting the whole document.
  /// Used for incremental writes after each onboarding answer.
  Future<Either<FirestoreFailure, Unit>> updateProfileFields({
    required String uid,
    required Map<String, dynamic> fields,
  });

  /// Marks onboarding as completed and sets the completedAt timestamp.
  Future<Either<FirestoreFailure, Unit>> completeOnboarding(String uid);
}
