import '../entities/order_entity.dart';
import '../repositories/order_repository.dart';

class OrderUpdateStatus {
  OrderUpdateStatus(this._repository);
  final OrderRepository _repository;

  Future<OrderEntity> call(String orderId, OrderStatus status) =>
      _repository.updateOrderStatus(orderId, status);
}