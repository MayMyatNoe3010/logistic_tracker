import 'package:equatable/equatable.dart';

enum OrderStatus {
  pending,
  assigned,
  pickedUp,
  inTransit,
  delivered,
  failed,
}

class OrderEntity extends Equatable {
  const OrderEntity({
    required this.id,
    required this.trackingNumber,
    required this.status,
    required this.pickupAddress,
    required this.deliveryAddress,
    this.driverId,
    this.pickupLat,
    this.pickupLng,
    this.deliveryLat,
    this.deliveryLng,
    this.eta,
    this.createdAt,
  });

  final String id;
  final String trackingNumber;
  final OrderStatus status;
  final String pickupAddress;
  final String deliveryAddress;
  final String? driverId;
  final double? pickupLat;
  final double? pickupLng;
  final double? deliveryLat;
  final double? deliveryLng;
  final DateTime? eta;
  final DateTime? createdAt;

  OrderEntity copyWith({
    String? id,
    String? trackingNumber,
    OrderStatus? status,
    String? pickupAddress,
    String? deliveryAddress,
    String? driverId,
    double? pickupLat,
    double? pickupLng,
    double? deliveryLat,
    double? deliveryLng,
    DateTime? eta,
    DateTime? createdAt,
  }) {
    return OrderEntity(
      id: id ?? this.id,
      trackingNumber: trackingNumber ?? this.trackingNumber,
      status: status ?? this.status,
      pickupAddress: pickupAddress ?? this.pickupAddress,
      deliveryAddress: deliveryAddress ?? this.deliveryAddress,
      driverId: driverId ?? this.driverId,
      pickupLat: pickupLat ?? this.pickupLat,
      pickupLng: pickupLng ?? this.pickupLng,
      deliveryLat: deliveryLat ?? this.deliveryLat,
      deliveryLng: deliveryLng ?? this.deliveryLng,
      eta: eta ?? this.eta,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  List<Object?> get props => [id, trackingNumber, status, driverId, eta];
}
