import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';
import '../../../../core/error/failures.dart';
import '../repositories/auth_repository.dart';

@lazySingleton
class SignOut {
  final AuthRepository _repository;
  const SignOut(this._repository);

  Future<Either<AuthFailure, Unit>> call() => _repository.signOut();
}
