import '../entities/location_entity.dart';

abstract class LocationRepository {
  Stream<LocationEntity> getLocationUpdates();
  Future<void> sendLocation(double lat, double lng, {String? driverId});
  Future<List<LocationEntity>> getLocationHistory(String driverId, {int limit = 50});

  /// Simulated tracking: start emitting location updates at given interval.
  /// No-op if not supported (e.g. remote-only impl). Production: start WorkManager.
  void startSimulatedUpdates({
    required Duration interval,
    double baseLat = 16.8661,
    double baseLng = 96.1951,
    String? driverId,
  });

  void stopSimulatedUpdates();
}
