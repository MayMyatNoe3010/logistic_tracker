import '../entities/order_entity.dart';

abstract class OrderRepository {
  Future<List<OrderEntity>> getOrders({String? driverId});
  Future<OrderEntity?> getOrderById(String id);
  Future<OrderEntity> updateOrderStatus(String orderId, OrderStatus status);
  Future<OrderEntity> assignOrder(String orderId, String driverId);
  Stream<List<OrderEntity>> watchOrders({String? driverId});
}
