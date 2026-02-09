import '../entities/order_entity.dart';
import '../repositories/order_repository.dart';

class OrdersGet {
  OrdersGet(this._repository);
  final OrderRepository _repository;

  Future<List<OrderEntity>> call({String? driverId}) =>
      _repository.getOrders(driverId: driverId);
}