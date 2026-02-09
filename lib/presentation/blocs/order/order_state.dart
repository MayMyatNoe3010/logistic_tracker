part of 'order_bloc.dart';

sealed class OrderState extends Equatable {
  const OrderState();

  @override
  List<Object?> get props => [];
}

final class OrderInitial extends OrderState {
  const OrderInitial();
}

final class OrderLoading extends OrderState {
  const OrderLoading();
}

final class OrderLoaded extends OrderState {
  const OrderLoaded(this.orders);
  final List<OrderEntity> orders;

  @override
  List<Object?> get props => [orders];
}

final class OrderError extends OrderState {
  const OrderError(this.message);
  final String message;

  @override
  List<Object?> get props => [message];
}
