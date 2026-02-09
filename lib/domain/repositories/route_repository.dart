import '../entities/location_entity.dart';
import '../entities/route_entity.dart';

abstract class RouteRepository {
  Future<RouteEntity> getOptimizedRoute(List<LocationEntity> waypoints);
}
