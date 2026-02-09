import 'package:flutter/material.dart';

import '../../domain/entities/order_entity.dart';

class StatusChip extends StatelessWidget {
  const StatusChip({super.key, required this.status});

  final OrderStatus status;

  @override
  Widget build(BuildContext context) {
    return Chip(
      label: Text(_label),
      backgroundColor: _color.withValues(alpha: 0.2),
    );
  }

  String get _label {
    switch (status) {
      case OrderStatus.pending:
        return 'Pending';
      case OrderStatus.assigned:
        return 'Assigned';
      case OrderStatus.pickedUp:
        return 'Picked Up';
      case OrderStatus.inTransit:
        return 'In Transit';
      case OrderStatus.delivered:
        return 'Delivered';
      case OrderStatus.failed:
        return 'Failed';
    }
  }

  Color get _color {
    switch (status) {
      case OrderStatus.pending:
        return Colors.grey;
      case OrderStatus.assigned:
        return Colors.blue;
      case OrderStatus.pickedUp:
        return Colors.orange;
      case OrderStatus.inTransit:
        return Colors.deepPurple;
      case OrderStatus.delivered:
        return Colors.green;
      case OrderStatus.failed:
        return Colors.red;
    }
  }
}
