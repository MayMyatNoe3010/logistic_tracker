import 'package:hive_flutter/hive_flutter.dart';

import '../../core/constants/app_constants.dart';
import '../../domain/entities/user_entity.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_remote_datasource.dart';
import '../models/user_model.dart';

class AuthRepositoryImpl implements AuthRepository {
  AuthRepositoryImpl(this._remote, this._prefs);
  final AuthRemoteDatasource _remote;
  final Box<dynamic> _prefs;

  UserEntity? _cachedUser;

  @override
  Future<UserEntity?> login(String email, String password) async {
    final user = await _remote.login(email, password);
    if (user != null) {
      await _prefs.put(AppConstants.keyUserId, user.id);
      await _prefs.put(AppConstants.keyUserRole, user.role.name);
      _cachedUser = user;
      return user;
    }
    return null;
  }

  @override
  Future<void> logout() async {
    await _prefs.delete(AppConstants.keyUserId);
    await _prefs.delete(AppConstants.keyUserRole);
    _cachedUser = null;
  }

  @override
  Future<UserEntity?> getCurrentUser() async {
    if (_cachedUser != null) return _cachedUser;
    final id = _prefs.get(AppConstants.keyUserId) as String?;
    final roleStr = _prefs.get(AppConstants.keyUserRole) as String?;
    if (id == null || roleStr == null) return null;
    final role = roleStr == 'admin' ? UserRole.admin : UserRole.driver;
    _cachedUser = UserModel(
      id: id,
      email: id == 'admin_1' ? 'admin@logistic.demo' : 'driver@logistic.demo',
      name: role == UserRole.admin ? 'Admin User' : 'Driver One',
      role: role,
    );
    return _cachedUser;
  }

  @override
  Stream<UserEntity?> watchCurrentUser() async* {
    yield await getCurrentUser();
  }
}
