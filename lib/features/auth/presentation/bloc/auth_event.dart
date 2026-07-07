sealed class AuthEvent {}

final class AuthStarted extends AuthEvent {}

final class AuthSignInWithEmailRequested extends AuthEvent {
  final String email;
  final String password;
  AuthSignInWithEmailRequested({required this.email, required this.password});
}

final class AuthSignUpWithEmailRequested extends AuthEvent {
  final String email;
  final String password;
  AuthSignUpWithEmailRequested({required this.email, required this.password});
}

final class AuthSignInWithGoogleRequested extends AuthEvent {}

final class AuthSignInWithAppleRequested extends AuthEvent {}

final class AuthSendPasswordResetRequested extends AuthEvent {
  final String email;
  AuthSendPasswordResetRequested(this.email);
}

final class AuthSignOutRequested extends AuthEvent {}
