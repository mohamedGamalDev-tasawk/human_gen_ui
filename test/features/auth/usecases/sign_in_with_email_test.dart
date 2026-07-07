import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';
import 'package:nabda/core/error/failures.dart';
import 'package:nabda/features/auth/domain/entities/user.dart';
import 'package:nabda/features/auth/domain/usecases/sign_in_with_email.dart';

import 'mock_auth_repository.dart';

void main() {
  late MockAuthRepository mockRepo;
  late SignInWithEmail useCase;

  setUp(() {
    mockRepo = MockAuthRepository();
    useCase = SignInWithEmail(mockRepo);
  });

  const tAuthUser = AuthUser(
    uid: '123',
    email: 'test@test.com',
    displayName: 'Test User',
    photoUrl: null,
    emailVerified: false,
  );

  test('returns AuthUser on success', () async {
    when(() => mockRepo.signInWithEmail(email: any(named: 'email'), password: any(named: 'password')))
        .thenAnswer((_) async => right(tAuthUser));

    final result = await useCase(email: 'test@test.com', password: '12345678');

    expect(result.isRight(), true);
    verify(() => mockRepo.signInWithEmail(email: 'test@test.com', password: '12345678')).called(1);
  });

  test('returns AuthFailure on repository failure', () async {
    when(() => mockRepo.signInWithEmail(email: any(named: 'email'), password: any(named: 'password')))
        .thenAnswer((_) async => left(const AuthFailure('Incorrect password.')));

    final result = await useCase(email: 'test@test.com', password: 'wrong');

    expect(result.isLeft(), true);
  });
}
