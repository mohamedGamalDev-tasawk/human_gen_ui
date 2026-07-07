import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';
import 'package:nabda/core/error/failures.dart';
import 'package:nabda/features/onboarding/domain/usecases/complete_onboarding.dart';
import 'mock_onboarding_repository.dart';

void main() {
  late MockOnboardingRepository mockRepo;
  late CompleteOnboarding useCase;

  const tUid = 'test-uid-123';

  setUp(() {
    mockRepo = MockOnboardingRepository();
    useCase = CompleteOnboarding(mockRepo);
  });

  test('returns Right(unit) on success', () async {
    when(() => mockRepo.completeOnboarding(tUid))
        .thenAnswer((_) async => right(unit));

    final result = await useCase(tUid);

    expect(result.isRight(), true);
    verify(() => mockRepo.completeOnboarding(tUid)).called(1);
  });

  test('returns FirestoreFailure on error', () async {
    when(() => mockRepo.completeOnboarding(tUid))
        .thenAnswer((_) async => left(const FirestoreFailure('Completion failed.')));

    final result = await useCase(tUid);

    expect(result.isLeft(), true);
  });
}
