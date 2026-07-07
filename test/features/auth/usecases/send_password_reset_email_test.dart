import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';
import 'package:nabda/features/auth/domain/usecases/send_password_reset_email.dart';

import 'mock_auth_repository.dart';

void main() {
  late MockAuthRepository mockRepo;
  late SendPasswordResetEmail useCase;

  setUp(() {
    mockRepo = MockAuthRepository();
    useCase = SendPasswordResetEmail(mockRepo);
  });

  test('returns unit on success', () async {
    when(() => mockRepo.sendPasswordResetEmail(any()))
        .thenAnswer((_) async => right(unit));

    final result = await useCase('test@test.com');

    expect(result.isRight(), true);
    verify(() => mockRepo.sendPasswordResetEmail('test@test.com')).called(1);
  });
}
