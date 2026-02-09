import '../entities/order_entity.dart';
import '../repositories/order_repository.dart';

class OrderAssign {
  OrderAssign(this._repository);
  final OrderRepository _repository;

  Future<OrderEntity> call(String orderId, String driverId) =>
      _repository.assignOrder(orderId, driverId);
}