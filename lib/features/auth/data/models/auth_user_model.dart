import 'package:firebase_auth/firebase_auth.dart' as fb;
import '../../domain/entities/user.dart';

/// Firebase-aware model extending [AuthUser].
/// Knows how to convert from a Firebase [User] object.
class AuthUserModel extends AuthUser {
  const AuthUserModel({
    required super.uid,
    super.email,
    super.displayName,
    super.photoUrl,
    required super.emailVerified,
  });

  factory AuthUserModel.fromFirebase(fb.User user) => AuthUserModel(
        uid: user.uid,
        email: user.email,
        displayName: user.displayName,
        photoUrl: user.photoURL,
        emailVerified: user.emailVerified,
      );
}
