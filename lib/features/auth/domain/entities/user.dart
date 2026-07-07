import 'package:equatable/equatable.dart';

/// Core domain entity representing an authenticated user.
/// No Firebase imports — pure Dart only.
class AuthUser extends Equatable {
  final String uid;
  final String? email;
  final String? displayName;
  final String? photoUrl;
  final bool emailVerified;

  const AuthUser({
    required this.uid,
    this.email,
    this.displayName,
    this.photoUrl,
    required this.emailVerified,
  });

  @override
  List<Object?> get props => [uid, email, displayName, photoUrl, emailVerified];
}
