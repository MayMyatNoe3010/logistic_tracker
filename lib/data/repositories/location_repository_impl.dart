import 'dart:async';

import '../../core/errors/exceptions.dart';
import '../../domain/entities/location_entity.dart';
import '../../domain/repositories/location_repository.dart';
import '../datasources/location_remote_datasource.dart';

/// Emits simulated GPS points on a timer. In production, plug in geolocator/background location.
class LocationRepositoryImpl implements LocationRepository {
  LocationRepositoryImpl(this._remote);
  final LocationRemoteDatasource _remote;

  StreamSubscription<LocationEntity>? _sub;
  final _locationController = StreamController<LocationEntity>.broadcast();

  @override
  void startSimulatedUpdates({
    required Duration interval,
    double baseLat = 16.8661,
    double baseLng = 96.1951,
    String? driverId,
  }) {
    stopSimulatedUpdates();
    var step = 0;
    void tick() {
      step++;
      final lat = baseLat + (step % 10) * 0.001;
      final lng = baseLng + (step % 10) * 0.001;
      _locationController.add(LocationEntity(
        lat: lat,
        lng: lng,
        timestamp: DateTime.now(),
        driverId: driverId,
      ));
    }

    tick();
    _sub = Stream<LocationEntity>.periodic(interval, (_) {
      tick();
      return LocationEntity(lat: 0, lng: 0);
    }).listen((_) {});
  }

  @override
  void stopSimulatedUpdates() {
    _sub?.cancel();
    _sub = null;
  }

  @override
  Stream<LocationEntity> getLocationUpdates() {
    return _locationController.stream;
  }

  @override
  Future<void> sendLocation(double lat, double lng, {String? driverId}) async {
    try {
      await _remote.sendLocation(lat, lng, driverId: driverId);
    } on NetworkException {
      rethrow;
    }
  }

  @override
  Future<List<LocationEntity>> getLocationHistory(String driverId, {int limit = 50}) async {
    return [];
  }
}
