import '../../core/errors/exceptions.dart';
import '../../core/network/fake_api_service.dart';
import '../models/driver_model.dart';

class DriverRemoteDatasource {
  DriverRemoteDatasource(this._api);
  final FakeApiService _api;

  Future<List<DriverModel>> getDrivers() async {
    if (!_api.isOnline) throw const NetworkException('Offline');
    final res = await _api.get('/drivers');
    final list = res['drivers'] as List<dynamic>? ?? [];
    return list
        .map((e) => DriverModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }
}
