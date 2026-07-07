import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';
import 'package:nabda/features/auth/domain/entities/user.dart';
import 'package:nabda/features/auth/domain/usecases/sign_in_with_apple.dart';

import 'mock_auth_repository.dart';

void main() {
  late MockAuthRepository mockRepo;
  late SignInWithApple useCase;

  setUp(() {
    mockRepo = MockAuthRepository();
    useCase = SignInWithApple(mockRepo);
  });

  const tAuthUser = AuthUser(
    uid: '123',
    email: 'test@test.com',
    displayName: 'Test User',
    photoUrl: null,
    emailVerified: false,
  );

  test('returns AuthUser on success', () async {
    when(() => mockRepo.signInWithApple())
        .thenAnswer((_) async => right(tAuthUser));

    final result = await useCase();

    expect(result.isRight(), true);
    verify(() => mockRepo.signInWithApple()).called(1);
  });
}
