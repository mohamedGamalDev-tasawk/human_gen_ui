import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';
import '../../../../core/error/failures.dart';
import '../repositories/onboarding_repository.dart';

@lazySingleton
class CompleteOnboarding {
  final OnboardingRepository _repository;
  const CompleteOnboarding(this._repository);

  Future<Either<FirestoreFailure, Unit>> call(String uid) =>
      _repository.completeOnboarding(uid);
}
