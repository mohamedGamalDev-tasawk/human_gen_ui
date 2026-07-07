import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';
import '../../../../core/error/failures.dart';
import '../entities/user.dart';
import '../repositories/auth_repository.dart';

@lazySingleton
class SignUpWithEmail {
  final AuthRepository _repository;
  const SignUpWithEmail(this._repository);

  Future<Either<AuthFailure, AuthUser>> call({
    required String email,
    required String password,
  }) => _repository.signUpWithEmail(email: email, password: password);
}
