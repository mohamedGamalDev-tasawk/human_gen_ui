import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';
import 'package:nabda/core/error/failures.dart';
import 'package:nabda/features/onboarding/domain/entities/onboarding_profile.dart';
import 'package:nabda/features/onboarding/domain/usecases/get_onboarding_profile.dart';
import 'mock_onboarding_repository.dart';

void main() {
  late MockOnboardingRepository mockRepo;
  late GetOnboardingProfile useCase;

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
    useCase = GetOnboardingProfile(mockRepo);
  });

  test('returns OnboardingProfile on success', () async {
    when(() => mockRepo.getProfile(tUid))
        .thenAnswer((_) async => right(tProfile));

    final result = await useCase(tUid);

    expect(result.isRight(), true);
    verify(() => mockRepo.getProfile(tUid)).called(1);
  });

  test('returns null (right) when no profile exists', () async {
    when(() => mockRepo.getProfile(tUid))
        .thenAnswer((_) async => right(null));

    final result = await useCase(tUid);

    expect(result.isRight(), true);
    expect(result.getOrElse((_) => tProfile), null);
  });

  test('returns FirestoreFailure on error', () async {
    when(() => mockRepo.getProfile(tUid))
        .thenAnswer((_) async => left(const FirestoreFailure('Read failed.')));

    final result = await useCase(tUid);

    expect(result.isLeft(), true);
  });
}
