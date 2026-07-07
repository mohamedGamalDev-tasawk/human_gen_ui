import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';
import 'package:nabda/features/auth/domain/usecases/sign_out.dart';

import 'mock_auth_repository.dart';

void main() {
  late MockAuthRepository mockRepo;
  late SignOut useCase;

  setUp(() {
    mockRepo = MockAuthRepository();
    useCase = SignOut(mockRepo);
  });

  test('returns unit on success', () async {
    when(() => mockRepo.signOut())
        .thenAnswer((_) async => right(unit));

    final result = await useCase();

    expect(result.isRight(), true);
    verify(() => mockRepo.signOut()).called(1);
  });
}
