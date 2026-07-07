import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';
import '../../../../core/error/failures.dart';
import '../repositories/onboarding_repository.dart';

@lazySingleton
class UpdateOnboardingFields {
  final OnboardingRepository _repository;
  const UpdateOnboardingFields(this._repository);

  Future<Either<FirestoreFailure, Unit>> call({
    required String uid,
    required Map<String, dynamic> fields,
  }) =>
      _repository.updateProfileFields(uid: uid, fields: fields);
}
