part of 'order_bloc.dart';

sealed class OrderEvent extends Equatable {
  const OrderEvent();

  @override
  List<Object?> get props => [];
}

final class OrderLoadRequested extends OrderEvent {
  const OrderLoadRequested({this.driverId});
  final String? driverId;

  @override
  List<Object?> get props => [driverId];
}

final class OrderStatusUpdateRequested extends OrderEvent {
  const OrderStatusUpdateRequested({required this.orderId, required this.status});
  final String orderId;
  final OrderStatus status;

  @override
  List<Object?> get props => [orderId, status];
}

final class OrderAssignRequested extends OrderEvent {
  const OrderAssignRequested({required this.orderId, required this.driverId});
  final String orderId;
  final String driverId;

  @override
  List<Object?> get props => [orderId, driverId];
}
