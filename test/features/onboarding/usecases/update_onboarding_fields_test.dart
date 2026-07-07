import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';
import 'package:nabda/core/error/failures.dart';
import 'package:nabda/features/onboarding/domain/usecases/update_onboarding_fields.dart';
import 'mock_onboarding_repository.dart';

void main() {
  late MockOnboardingRepository mockRepo;
  late UpdateOnboardingFields useCase;

  const tUid = 'test-uid-123';
  final tFields = {'primary_goal': 'Run daily'};

  setUp(() {
    mockRepo = MockOnboardingRepository();
    useCase = UpdateOnboardingFields(mockRepo);
  });

  test('returns Right(unit) on success', () async {
    when(() => mockRepo.updateProfileFields(uid: tUid, fields: any(named: 'fields')))
        .thenAnswer((_) async => right(unit));

    final result = await useCase(uid: tUid, fields: tFields);

    expect(result.isRight(), true);
    verify(() => mockRepo.updateProfileFields(uid: tUid, fields: tFields)).called(1);
  });

  test('returns FirestoreFailure on error', () async {
    when(() => mockRepo.updateProfileFields(uid: tUid, fields: any(named: 'fields')))
        .thenAnswer((_) async => left(const FirestoreFailure('Update failed.')));

    final result = await useCase(uid: tUid, fields: tFields);

    expect(result.isLeft(), true);
  });
}
