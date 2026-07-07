import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';
import '../../../../core/error/failures.dart';
import '../entities/onboarding_profile.dart';
import '../repositories/onboarding_repository.dart';

@lazySingleton
class SaveOnboardingProfile {
  final OnboardingRepository _repository;
  const SaveOnboardingProfile(this._repository);

  Future<Either<FirestoreFailure, Unit>> call({
    required String uid,
    required OnboardingProfile profile,
  }) =>
      _repository.saveProfile(uid: uid, profile: profile);
}
