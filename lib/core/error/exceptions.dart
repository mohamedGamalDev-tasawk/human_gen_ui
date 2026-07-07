// Exceptions thrown by data sources.
//
// These are **internal** to the Data layer. Repository implementations catch
// them and convert them into [Failure] objects before crossing into the Domain.
// Presentation code should never see these directly.


/// Thrown when a Firebase Auth operation fails.
class AuthException implements Exception {
  final String message;
  const AuthException(this.message);

  @override
  String toString() => 'AuthException: $message';
}

/// Thrown when a Firestore read or write fails.
class FirestoreException implements Exception {
  final String message;
  const FirestoreException(this.message);

  @override
  String toString() => 'FirestoreException: $message';
}

/// Thrown when the AI service returns an error or times out.
class AiException implements Exception {
  final String message;
  const AiException(this.message);

  @override
  String toString() => 'AiException: $message';
}

/// Thrown when the AI returns JSON that fails schema validation.
class AiSchemaException implements Exception {
  final String message;
  const AiSchemaException(this.message);

  @override
  String toString() => 'AiSchemaException: $message';
}

/// Thrown when there is no active network connection.
class NetworkException implements Exception {
  final String message;
  const NetworkException(this.message);

  @override
  String toString() => 'NetworkException: $message';
}
