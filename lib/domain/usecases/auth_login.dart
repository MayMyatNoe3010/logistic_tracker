import '../entities/user_entity.dart';
import '../repositories/auth_repository.dart';

class AuthLogin {
  AuthLogin(this._repository);
  final AuthRepository _repository;

  Future<UserEntity?> call(String email, String password) =>
      _repository.login(email, password);
}