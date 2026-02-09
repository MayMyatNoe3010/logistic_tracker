import '../../core/errors/exceptions.dart';
import '../../core/errors/failures.dart';
import '../../domain/entities/driver_entity.dart';
import '../../domain/repositories/driver_repository.dart';
import '../datasources/driver_remote_datasource.dart';

class DriverRepositoryImpl implements DriverRepository {
  DriverRepositoryImpl(this._remote);
  final DriverRemoteDatasource _remote;

  @override
  Future<List<DriverEntity>> getDrivers() async {
    try {
      return await _remote.getDrivers();
    } on NetworkException {
      rethrow;
    } on ServerException catch (e) {
      throw ServerFailure(e.message);
    }
  }
}
