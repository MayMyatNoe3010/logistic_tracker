import '../../core/errors/exceptions.dart';
import '../../core/network/fake_api_service.dart';
import '../models/user_model.dart';

class AuthRemoteDatasource {
  AuthRemoteDatasource(this._api);

  final FakeApiService _api;

  Future<UserModel?> login(String email, String password) async {
    if (!_api.isOnline) throw const NetworkException('Offline');
    final res = await _api.post('/auth/login', <String, dynamic>{
      'email': email,
      'password': password,
    });
    if (res['success'] != true) return null;
    final user = res['user'] as Map<String, dynamic>?;
    if (user == null) return null;
    return UserModel.fromJson(user);
  }
}
