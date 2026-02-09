import '../../core/errors/exceptions.dart';
import '../../core/network/fake_api_service.dart';
import '../../domain/entities/order_entity.dart';
import '../models/order_model.dart';

class OrderRemoteDatasource {
  OrderRemoteDatasource(this._api);
  final FakeApiService _api;

  Future<List<OrderModel>> getOrders() async {
    if (!_api.isOnline) throw const NetworkException('Offline');
    final res = await _api.get('/orders');
    final list = res['orders'] as List<dynamic>? ?? [];
    return list
        .map((e) => OrderModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<OrderModel> updateStatus(String orderId, OrderStatus status) async {
    if (!_api.isOnline) throw const NetworkException('Offline');
    final res = await _api.put('/delivery/status', <String, dynamic>{
      'orderId': orderId,
      'status': OrderModel.statusToApiString(status),
    });
    final order = res['order'] as Map<String, dynamic>?;
    if (order != null) return OrderModel.fromJson(order);
    throw const ServerException('Invalid response');
  }

  Future<OrderModel> assign(String orderId, String driverId) async {
    if (!_api.isOnline) throw const NetworkException('Offline');
    final res = await _api.put('/orders/assign', <String, dynamic>{
      'orderId': orderId,
      'driverId': driverId,
    });
    final order = res['order'] as Map<String, dynamic>?;
    if (order != null) return OrderModel.fromJson(order);
    throw const ServerException('Invalid response');
  }
}
