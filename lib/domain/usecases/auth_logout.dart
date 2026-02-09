import '../repositories/auth_repository.dart';

class AuthLogout {
  AuthLogout(this._repository);
  final AuthRepository _repository;

  Future<void> call() => _repository.logout();
}