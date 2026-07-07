import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';
import '../../../../core/error/failures.dart';
import '../repositories/auth_repository.dart';

@lazySingleton
class SendPasswordResetEmail {
  final AuthRepository _repository;
  const SendPasswordResetEmail(this._repository);

  Future<Either<AuthFailure, Unit>> call(String email) =>
      _repository.sendPasswordResetEmail(email);
}
