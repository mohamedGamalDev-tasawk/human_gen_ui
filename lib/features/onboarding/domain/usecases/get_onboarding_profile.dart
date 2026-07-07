import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';
import '../../../../core/error/failures.dart';
import '../entities/onboarding_profile.dart';
import '../repositories/onboarding_repository.dart';

@lazySingleton
class GetOnboardingProfile {
  final OnboardingRepository _repository;
  const GetOnboardingProfile(this._repository);

  Future<Either<FirestoreFailure, OnboardingProfile?>> call(String uid) =>
      _repository.getProfile(uid);
}
