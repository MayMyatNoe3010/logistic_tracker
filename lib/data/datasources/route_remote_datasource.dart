import '../../core/errors/exceptions.dart';
import '../../core/network/fake_api_service.dart';
import '../../domain/entities/location_entity.dart';
import '../../domain/entities/route_entity.dart';
import '../models/location_model.dart';

class RouteRemoteDatasource {
  RouteRemoteDatasource(this._api);
  final FakeApiService _api;

  Future<RouteEntity> getOptimizedRoute(List<LocationEntity> waypoints) async {
    if (!_api.isOnline) throw const NetworkException('Offline');
    final body = <String, dynamic>{
      'waypoints': waypoints
          .map((e) => <String, double>{'lat': e.lat, 'lng': e.lng})
          .toList(),
    };
    final res = await _api.post('/routes/optimize', body);
    final polyline = (res['polyline'] as List<dynamic>? ?? [])
        .map((e) => LocationModel.fromJson(e as Map<String, dynamic>))
        .toList();
    return RouteEntity(
      polyline: polyline,
      etaMinutes: res['etaMinutes'] as int?,
      distanceKm: (res['distanceKm'] as num?)?.toDouble(),
    );
  }
}
