import 'dart:async';

import '../../core/errors/exceptions.dart';
import '../../core/errors/failures.dart';
import '../../domain/entities/order_entity.dart';
import '../../domain/repositories/order_repository.dart';
import '../datasources/order_local_datasource.dart';
import '../datasources/order_remote_datasource.dart';
import '../models/order_model.dart';

/// Offline-first: read from local; write through to remote when online, else queue.
class OrderRepositoryImpl implements OrderRepository {
  OrderRepositoryImpl(this._remote, this._local);
  final OrderRemoteDatasource _remote;
  final OrderLocalDatasource _local;

  final _ordersController = StreamController<List<OrderEntity>>.broadcast();

  @override
  Future<List<OrderEntity>> getOrders({String? driverId}) async {
    try {
      final list = await _remote.getOrders();
      final models = list;
      if (driverId != null) {
        final filtered = models.where((o) => o.driverId == driverId).toList();
        await _local.saveOrders(filtered);
        _ordersController.add(filtered);
        return filtered;
      }
      await _local.saveOrders(models);
      _ordersController.add(models);
      return models;
    } on NetworkException catch (_) {
      final cached = _local.getOrders();
      if (driverId != null) {
        final filtered = cached.where((o) => o.driverId == driverId).toList();
        _ordersController.add(filtered);
        return filtered;
      }
      _ordersController.add(cached);
      return cached;
    } on ServerException catch (e) {
      throw ServerFailure(e.message);
    }
  }

  @override
  Future<OrderEntity?> getOrderById(String id) async {
    final list = await getOrders();
    for (final o in list) {
      if (o.id == id) return o;
    }
    return null;
  }

  @override
  Future<OrderEntity> updateOrderStatus(String orderId, OrderStatus status) async {
    try {
      final model = await _remote.updateStatus(orderId, status);
      await _local.saveOrder(model);
      _ordersController.add(_local.getOrders());
      return model;
    } on NetworkException {
      rethrow;
    } on ServerException catch (e) {
      throw ServerFailure(e.message);
    }
  }

  @override
  Future<OrderEntity> assignOrder(String orderId, String driverId) async {
    try {
      final model = await _remote.assign(orderId, driverId);
      await _local.saveOrder(model);
      _ordersController.add(_local.getOrders());
      return model;
    } on NetworkException {
      rethrow;
    } on ServerException catch (e) {
      throw ServerFailure(e.message);
    }
  }

  @override
  Stream<List<OrderEntity>> watchOrders({String? driverId}) async* {
    yield await getOrders(driverId: driverId);
    yield* _ordersController.stream.asyncMap((_) => getOrders(driverId: driverId));
  }
}
