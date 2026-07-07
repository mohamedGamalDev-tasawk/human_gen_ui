import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';
import 'package:nabda/features/auth/domain/entities/user.dart';
import 'package:nabda/features/auth/domain/usecases/sign_up_with_email.dart';

import 'mock_auth_repository.dart';

void main() {
  late MockAuthRepository mockRepo;
  late SignUpWithEmail useCase;

  setUp(() {
    mockRepo = MockAuthRepository();
    useCase = SignUpWithEmail(mockRepo);
  });

  const tAuthUser = AuthUser(
    uid: '123',
    email: 'test@test.com',
    displayName: 'Test User',
    photoUrl: null,
    emailVerified: false,
  );

  test('returns AuthUser on success', () async {
    when(() => mockRepo.signUpWithEmail(email: any(named: 'email'), password: any(named: 'password')))
        .thenAnswer((_) async => right(tAuthUser));

    final result = await useCase(email: 'test@test.com', password: '12345678');

    expect(result.isRight(), true);
    verify(() => mockRepo.signUpWithEmail(email: 'test@test.com', password: '12345678')).called(1);
  });
}
