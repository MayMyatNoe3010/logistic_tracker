import 'package:hive_flutter/hive_flutter.dart';

import '../../core/constants/app_constants.dart';
import '../models/order_model.dart';

class OrderLocalDatasource {
  OrderLocalDatasource(this._box);
  final Box<dynamic> _box;

  static const String _keyOrders = 'orders';

  List<OrderModel> getOrders() {
    final list = _box.get(_keyOrders) as List<dynamic>? ?? [];
    return list
        .map((e) => OrderModel.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList();
  }

  Future<void> saveOrders(List<OrderModel> orders) async {
    await _box.put(
      _keyOrders,
      orders.map((e) => e.toJson()).toList(),
    );
  }

  Future<void> saveOrder(OrderModel order) async {
    final list = getOrders();
    final idx = list.indexWhere((o) => o.id == order.id);
    if (idx >= 0) {
      list[idx] = order;
    } else {
      list.add(order);
    }
    await saveOrders(list);
  }

  Future<void> clear() async {
    await _box.delete(_keyOrders);
  }
}
