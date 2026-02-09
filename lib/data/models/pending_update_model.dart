import '../../domain/entities/pending_update_entity.dart';

class PendingUpdateModel extends PendingUpdateEntity {
  const PendingUpdateModel({
    required super.id,
    required super.type,
    required super.payload,
    required super.createdAt,
  });

  static PendingUpdateType _typeFromString(String? s) {
    switch (s) {
      case 'orderStatus':
        return PendingUpdateType.orderStatus;
      case 'location':
        return PendingUpdateType.location;
      case 'assignment':
        return PendingUpdateType.assignment;
      default:
        return PendingUpdateType.orderStatus;
    }
  }

  static String _typeToString(PendingUpdateType t) {
    switch (t) {
      case PendingUpdateType.orderStatus:
        return 'orderStatus';
      case PendingUpdateType.location:
        return 'location';
      case PendingUpdateType.assignment:
        return 'assignment';
    }
  }

  factory PendingUpdateModel.fromJson(Map<String, dynamic> json) {
    return PendingUpdateModel(
      id: json['id'] as String? ?? '',
      type: _typeFromString(json['type'] as String?),
      payload: Map<String, dynamic>.from(json['payload'] as Map<dynamic, dynamic>? ?? {}),
      createdAt: DateTime.tryParse(json['createdAt'] as String? ?? '') ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
        'id': id,
        'type': _typeToString(type),
        'payload': payload,
        'createdAt': createdAt.toIso8601String(),
      };
}
