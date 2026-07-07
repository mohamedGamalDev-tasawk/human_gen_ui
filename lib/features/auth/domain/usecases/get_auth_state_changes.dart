import 'package:injectable/injectable.dart';
import '../entities/user.dart';
import '../repositories/auth_repository.dart';

@lazySingleton
class GetAuthStateChanges {
  final AuthRepository _repository;
  const GetAuthStateChanges(this._repository);

  Stream<AuthUser?> call() => _repository.authStateChanges;
}
