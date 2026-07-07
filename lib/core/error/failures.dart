import 'package:equatable/equatable.dart';

/// Base class for all domain-layer failures.
///
/// Repository implementations catch exceptions from data sources and convert
/// them into [Failure] subclasses before returning them via `Either`.
sealed class Failure extends Equatable {
  /// Human-readable description of what went wrong.
  final String message;

  const Failure(this.message);

  @override
  List<Object> get props => [message];
}

/// Failure originating from Firebase Authentication.
final class AuthFailure extends Failure {
  const AuthFailure(super.message);
}

/// Failure originating from Firestore read / write operations.
final class FirestoreFailure extends Failure {
  const FirestoreFailure(super.message);
}

/// Failure from the AI service (Gemini / Firebase AI Logic).
final class AiFailure extends Failure {
  const AiFailure(super.message);
}

/// Failure caused by missing or degraded network connectivity.
final class NetworkFailure extends Failure {
  const NetworkFailure(super.message);
}

/// Catch-all for unexpected failures not covered by the above.
final class UnknownFailure extends Failure {
  const UnknownFailure(super.message);
}
