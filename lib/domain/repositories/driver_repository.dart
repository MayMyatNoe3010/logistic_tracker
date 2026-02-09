import '../entities/driver_entity.dart';

abstract class DriverRepository {
  Future<List<DriverEntity>> getDrivers();
}
