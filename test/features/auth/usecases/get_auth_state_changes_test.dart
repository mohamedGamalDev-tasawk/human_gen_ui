import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:nabda/features/auth/domain/entities/user.dart';
import 'package:nabda/features/auth/domain/usecases/get_auth_state_changes.dart';

import 'mock_auth_repository.dart';

void main() {
  late MockAuthRepository mockRepo;
  late GetAuthStateChanges useCase;

  setUp(() {
    mockRepo = MockAuthRepository();
    useCase = GetAuthStateChanges(mockRepo);
  });

  const tAuthUser = AuthUser(
    uid: '123',
    email: 'test@test.com',
    displayName: 'Test User',
    photoUrl: null,
    emailVerified: false,
  );

  test('should get stream of auth user from the repository', () async {
    when(() => mockRepo.authStateChanges).thenAnswer((_) => Stream.value(tAuthUser));

    final result = useCase();

    expect(result, emits(tAuthUser));
    verify(() => mockRepo.authStateChanges).called(1);
  });
}
