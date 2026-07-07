import '../../domain/entities/user.dart';

sealed class AuthState {}

final class AuthInitial extends AuthState {}

final class AuthLoading extends AuthState {}

final class AuthAuthenticated extends AuthState {
  final AuthUser user;
  AuthAuthenticated(this.user);
}

final class AuthUnauthenticated extends AuthState {}

final class AuthPasswordResetSent extends AuthState {}

final class AuthError extends AuthState {
  final String message;
  AuthError(this.message);
}
