import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';
import '../../../../core/error/exceptions.dart';
import '../../../../core/error/failures.dart';
import '../../domain/entities/onboarding_profile.dart';
import '../../domain/repositories/onboarding_repository.dart';
import '../datasources/onboarding_remote_data_source.dart';
import '../models/onboarding_profile_model.dart';

@LazySingleton(as: OnboardingRepository)
class OnboardingRepositoryImpl implements OnboardingRepository {
  OnboardingRepositoryImpl(this._remoteDataSource);
  final OnboardingRemoteDataSource _remoteDataSource;

  @override
  Future<Either<FirestoreFailure, OnboardingProfile?>> getProfile(
    String uid,
  ) async {
    try {
      final model = await _remoteDataSource.getProfile(uid);
      return right(model);
    } on FirestoreException catch (e) {
      return left(FirestoreFailure(e.message));
    } catch (_) {
      return left(const FirestoreFailure('Could not load your profile.'));
    }
  }

  @override
  Future<Either<FirestoreFailure, Unit>> saveProfile({
    required String uid,
    required OnboardingProfile profile,
  }) async {
    try {
      await _remoteDataSource.saveProfile(
        uid: uid,
        profile: OnboardingProfileModel.fromEntity(profile),
      );
      return right(unit);
    } on FirestoreException catch (e) {
      return left(FirestoreFailure(e.message));
    } catch (_) {
      return left(const FirestoreFailure('Could not save your profile.'));
    }
  }

  @override
  Future<Either<FirestoreFailure, Unit>> updateProfileFields({
    required String uid,
    required Map<String, dynamic> fields,
  }) async {
    try {
      await _remoteDataSource.updateProfileFields(uid: uid, fields: fields);
      return right(unit);
    } on FirestoreException catch (e) {
      return left(FirestoreFailure(e.message));
    } catch (_) {
      return left(const FirestoreFailure('Could not update your profile.'));
    }
  }

  @override
  Future<Either<FirestoreFailure, Unit>> completeOnboarding(String uid) async {
    try {
      await _remoteDataSource.completeOnboarding(uid);
      return right(unit);
    } on FirestoreException catch (e) {
      return left(FirestoreFailure(e.message));
    } catch (_) {
      return left(
        const FirestoreFailure('Could not complete onboarding. Try again.'),
      );
    }
  }
}
