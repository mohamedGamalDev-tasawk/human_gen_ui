import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';
import 'package:nabda/core/error/failures.dart';
import 'package:nabda/features/auth/domain/entities/user.dart';
import 'package:nabda/features/auth/domain/usecases/get_auth_state_changes.dart';
import 'package:nabda/features/auth/domain/usecases/send_password_reset_email.dart';
import 'package:nabda/features/auth/domain/usecases/sign_in_with_apple.dart';
import 'package:nabda/features/auth/domain/usecases/sign_in_with_email.dart';
import 'package:nabda/features/auth/domain/usecases/sign_in_with_google.dart';
import 'package:nabda/features/auth/domain/usecases/sign_out.dart';
import 'package:nabda/features/auth/domain/usecases/sign_up_with_email.dart';
import 'package:nabda/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:nabda/features/auth/presentation/bloc/auth_event.dart';
import 'package:nabda/features/auth/presentation/bloc/auth_state.dart';

class MockGetAuthStateChanges extends Mock implements GetAuthStateChanges {}
class MockSignInWithEmail extends Mock implements SignInWithEmail {}
class MockSignUpWithEmail extends Mock implements SignUpWithEmail {}
class MockSignInWithGoogle extends Mock implements SignInWithGoogle {}
class MockSignInWithApple extends Mock implements SignInWithApple {}
class MockSendPasswordResetEmail extends Mock implements SendPasswordResetEmail {}
class MockSignOut extends Mock implements SignOut {}

void main() {
  late MockGetAuthStateChanges mockGetAuthStateChanges;
  late MockSignInWithEmail mockSignInWithEmail;
  late MockSignUpWithEmail mockSignUpWithEmail;
  late MockSignInWithGoogle mockSignInWithGoogle;
  late MockSignInWithApple mockSignInWithApple;
  late MockSendPasswordResetEmail mockSendPasswordResetEmail;
  late MockSignOut mockSignOut;

  setUp(() {
    mockGetAuthStateChanges = MockGetAuthStateChanges();
    mockSignInWithEmail = MockSignInWithEmail();
    mockSignUpWithEmail = MockSignUpWithEmail();
    mockSignInWithGoogle = MockSignInWithGoogle();
    mockSignInWithApple = MockSignInWithApple();
    mockSendPasswordResetEmail = MockSendPasswordResetEmail();
    mockSignOut = MockSignOut();
  });

  const tAuthUser = AuthUser(
    uid: '123',
    email: 'test@test.com',
    displayName: 'Test User',
    photoUrl: null,
    emailVerified: false,
  );

  blocTest<AuthBloc, AuthState>(
    'emits [AuthLoading, AuthAuthenticated] on successful email sign-in',
    build: () {
      when(() => mockSignInWithEmail(email: any(named: 'email'), password: any(named: 'password')))
          .thenAnswer((_) async => right(tAuthUser));
      return AuthBloc(
        getAuthStateChanges: mockGetAuthStateChanges,
        signInWithEmail: mockSignInWithEmail,
        signUpWithEmail: mockSignUpWithEmail,
        signInWithGoogle: mockSignInWithGoogle,
        signInWithApple: mockSignInWithApple,
        sendPasswordResetEmail: mockSendPasswordResetEmail,
        signOut: mockSignOut,
      );
    },
    act: (bloc) => bloc.add(AuthSignInWithEmailRequested(
      email: 'test@test.com', password: '12345678',
    )),
    expect: () => [isA<AuthLoading>(), isA<AuthAuthenticated>()],
  );

  blocTest<AuthBloc, AuthState>(
    'emits [AuthLoading, AuthError] on sign-in failure',
    build: () {
      when(() => mockSignInWithEmail(email: any(named: 'email'), password: any(named: 'password')))
          .thenAnswer((_) async => left(const AuthFailure('Incorrect password.')));
      return AuthBloc(
        getAuthStateChanges: mockGetAuthStateChanges,
        signInWithEmail: mockSignInWithEmail,
        signUpWithEmail: mockSignUpWithEmail,
        signInWithGoogle: mockSignInWithGoogle,
        signInWithApple: mockSignInWithApple,
        sendPasswordResetEmail: mockSendPasswordResetEmail,
        signOut: mockSignOut,
      );
    },
    act: (bloc) => bloc.add(AuthSignInWithEmailRequested(
      email: 'test@test.com', password: 'wrong',
    )),
    expect: () => [isA<AuthLoading>(), isA<AuthError>()],
  );
}
