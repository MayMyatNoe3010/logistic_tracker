import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';

import '../../../domain/entities/order_entity.dart';
import '../../../domain/entities/driver_entity.dart';
import '../../../domain/usecases/orders_get.dart';
import '../../../domain/usecases/order_update_status.dart';
import '../../../domain/usecases/order_assign.dart';

part 'order_event.dart';
part 'order_state.dart';

class OrderBloc extends Bloc<OrderEvent, OrderState> {
  OrderBloc({
    required OrdersGet getOrdersUseCase,
    required OrderUpdateStatus updateStatusUseCase,
    required OrderAssign assignOrderUseCase,
  })  : _getOrders = getOrdersUseCase,
        _updateStatus = updateStatusUseCase,
        _assignOrder = assignOrderUseCase,
        super(const OrderInitial()) {
    on<OrderLoadRequested>(_onLoadRequested);
    on<OrderStatusUpdateRequested>(_onStatusUpdateRequested);
    on<OrderAssignRequested>(_onAssignRequested);
  }

  final OrdersGet _getOrders;
  final OrderUpdateStatus _updateStatus;
  final OrderAssign _assignOrder;

  Future<void> _onLoadRequested(OrderLoadRequested event, Emitter<OrderState> emit) async {
    emit(const OrderLoading());
    try {
      final orders = await _getOrders(driverId: event.driverId);
      emit(OrderLoaded(orders));
    } catch (e) {
      emit(OrderError(e.toString()));
    }
  }

  Future<void> _onStatusUpdateRequested(OrderStatusUpdateRequested event, Emitter<OrderState> emit) async {
    final current = state;
    if (current is! OrderLoaded) return;
    try {
      final updated = await _updateStatus(event.orderId, event.status);
      final list = current.orders.map((o) => o.id == updated.id ? updated : o).toList();
      emit(OrderLoaded(list));
    } catch (e) {
      emit(OrderError(e.toString()));
    }
  }

  Future<void> _onAssignRequested(OrderAssignRequested event, Emitter<OrderState> emit) async {
    final current = state;
    if (current is! OrderLoaded) return;
    try {
      final updated = await _assignOrder(event.orderId, event.driverId);
      final list = current.orders.map((o) => o.id == updated.id ? updated : o).toList();
      emit(OrderLoaded(list));
    } catch (e) {
      emit(OrderError(e.toString()));
    }
  }
}
