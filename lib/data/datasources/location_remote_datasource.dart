import '../../core/errors/exceptions.dart';
import '../../core/network/fake_api_service.dart';
import '../models/location_model.dart';

class LocationRemoteDatasource {
  LocationRemoteDatasource(this._api);
  final FakeApiService _api;

  Future<void> sendLocation(double lat, double lng, {String? driverId}) async {
    if (!_api.isOnline) throw const NetworkException('Offline');
    await _api.post('/locations', <String, dynamic>{
      'lat': lat,
      'lng': lng,
      'driverId': driverId,
    });
  }
}
