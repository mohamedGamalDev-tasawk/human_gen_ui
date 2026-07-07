import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';
import 'package:nabda/core/error/failures.dart';
import 'package:nabda/features/onboarding/domain/entities/onboarding_profile.dart';
import 'package:nabda/features/onboarding/domain/usecases/save_onboarding_profile.dart';
import 'mock_onboarding_repository.dart';

void main() {
  late MockOnboardingRepository mockRepo;
  late SaveOnboardingProfile useCase;

  const tUid = 'test-uid-123';
  const tProfile = OnboardingProfile(
    primaryGoal: 'Run every morning',
    goalCategory: 'fitness',
    availableDays: ['mon', 'wed', 'fri'],
    difficultyPreference: 'medium',
    onboardingStatus: 'in_progress',
  );

  setUp(() {
    mockRepo = MockOnboardingRepository();
    useCase = SaveOnboardingProfile(mockRepo);
    registerFallbackValue(tProfile);
  });

  test('returns Right(unit) on success', () async {
    when(() => mockRepo.saveProfile(uid: tUid, profile: any(named: 'profile')))
        .thenAnswer((_) async => right(unit));

    final result = await useCase(uid: tUid, profile: tProfile);

    expect(result.isRight(), true);
    verify(() => mockRepo.saveProfile(uid: tUid, profile: tProfile)).called(1);
  });

  test('returns FirestoreFailure on error', () async {
    when(() => mockRepo.saveProfile(uid: tUid, profile: any(named: 'profile')))
        .thenAnswer((_) async => left(const FirestoreFailure('Write failed.')));

    final result = await useCase(uid: tUid, profile: tProfile);

    expect(result.isLeft(), true);
  });
}
