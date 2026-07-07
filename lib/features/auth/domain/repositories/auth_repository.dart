import 'package:fpdart/fpdart.dart';
import '../../../../core/error/failures.dart';
import '../entities/user.dart';

abstract interface class AuthRepository {
  /// Stream of auth state changes. Emits null when signed out.
  Stream<AuthUser?> get authStateChanges;

  Future<Either<AuthFailure, AuthUser>> signInWithEmail({
    required String email,
    required String password,
  });

  Future<Either<AuthFailure, AuthUser>> signUpWithEmail({
    required String email,
    required String password,
  });

  Future<Either<AuthFailure, AuthUser>> signInWithGoogle();

  Future<Either<AuthFailure, AuthUser>> signInWithApple();

  Future<Either<AuthFailure, Unit>> sendPasswordResetEmail(String email);

  Future<Either<AuthFailure, Unit>> signOut();
}
