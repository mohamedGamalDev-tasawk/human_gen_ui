import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';
import '../../../../core/error/failures.dart';
import '../entities/user.dart';
import '../repositories/auth_repository.dart';

@lazySingleton
class SignInWithApple {
  final AuthRepository _repository;
  const SignInWithApple(this._repository);

  Future<Either<AuthFailure, AuthUser>> call() => _repository.signInWithApple();
}
