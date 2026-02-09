import '../entities/location_entity.dart';
import '../entities/route_entity.dart';
import '../repositories/route_repository.dart';

class RouteOptimize {
  RouteOptimize(this._repository);
  final RouteRepository _repository;

  Future<RouteEntity> call(List<LocationEntity> waypoints) =>
      _repository.getOptimizedRoute(waypoints);
}