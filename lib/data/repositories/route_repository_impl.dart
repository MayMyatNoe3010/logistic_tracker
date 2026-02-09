import '../../core/errors/exceptions.dart';
import '../../core/errors/failures.dart';
import '../../domain/entities/location_entity.dart';
import '../../domain/entities/route_entity.dart';
import '../../domain/repositories/route_repository.dart';
import '../datasources/route_remote_datasource.dart';

class RouteRepositoryImpl implements RouteRepository {
  RouteRepositoryImpl(this._remote);
  final RouteRemoteDatasource _remote;

  @override
  Future<RouteEntity> getOptimizedRoute(List<LocationEntity> waypoints) async {
    try {
      return await _remote.getOptimizedRoute(waypoints);
    } on NetworkException {
      rethrow;
    } on ServerException catch (e) {
      throw ServerFailure(e.message);
    }
  }
}
