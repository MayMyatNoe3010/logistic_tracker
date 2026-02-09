import '../../domain/entities/order_entity.dart';

class OrderModel extends OrderEntity {
  const OrderModel({
    required super.id,
    required super.trackingNumber,
    required super.status,
    required super.pickupAddress,
    required super.deliveryAddress,
    super.driverId,
    super.pickupLat,
    super.pickupLng,
    super.deliveryLat,
    super.deliveryLng,
    super.eta,
    super.createdAt,
  });

  static OrderStatus _statusFromString(String? s) {
    switch (s?.toLowerCase()) {
      case 'pending':
        return OrderStatus.pending;
      case 'assigned':
        return OrderStatus.assigned;
      case 'picked_up':
        return OrderStatus.pickedUp;
      case 'in_transit':
        return OrderStatus.inTransit;
      case 'delivered':
        return OrderStatus.delivered;
      case 'failed':
        return OrderStatus.failed;
      default:
        return OrderStatus.pending;
    }
  }

  static String statusToApiString(OrderStatus s) {
    switch (s) {
      case OrderStatus.pending:
        return 'pending';
      case OrderStatus.assigned:
        return 'assigned';
      case OrderStatus.pickedUp:
        return 'picked_up';
      case OrderStatus.inTransit:
        return 'in_transit';
      case OrderStatus.delivered:
        return 'delivered';
      case OrderStatus.failed:
        return 'failed';
    }
  }

  factory OrderModel.fromJson(Map<String, dynamic> json) {
    DateTime? parse(String? v) {
      if (v == null) return null;
      return DateTime.tryParse(v as String);
    }
    return OrderModel(
      id: json['id'] as String? ?? '',
      trackingNumber: json['trackingNumber'] as String? ?? '',
      status: _statusFromString(json['status'] as String?),
      pickupAddress: json['pickupAddress'] as String? ?? '',
      deliveryAddress: json['deliveryAddress'] as String? ?? '',
      driverId: json['driverId'] as String?,
      pickupLat: (json['pickupLat'] as num?)?.toDouble(),
      pickupLng: (json['pickupLng'] as num?)?.toDouble(),
      deliveryLat: (json['deliveryLat'] as num?)?.toDouble(),
      deliveryLng: (json['deliveryLng'] as num?)?.toDouble(),
      eta: parse(json['eta'] as String?),
      createdAt: parse(json['createdAt'] as String?),
    );
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
        'id': id,
        'trackingNumber': trackingNumber,
        'status': statusToApiString(status),
        'pickupAddress': pickupAddress,
        'deliveryAddress': deliveryAddress,
        'driverId': driverId,
        'pickupLat': pickupLat,
        'pickupLng': pickupLng,
        'deliveryLat': deliveryLat,
        'deliveryLng': deliveryLng,
        'eta': eta?.toIso8601String(),
        'createdAt': createdAt?.toIso8601String(),
      };
}
