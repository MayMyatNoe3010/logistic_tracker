import 'package:flutter/material.dart';

import '../../domain/entities/order_entity.dart';
import 'status_chip.dart';

class OrderListTile extends StatelessWidget {
  const OrderListTile({
    super.key,
    required this.order,
    required this.onTap,
    this.trailing,
  });

  final OrderEntity order;
  final VoidCallback onTap;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        title: Text(order.trackingNumber),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(order.deliveryAddress, maxLines: 1, overflow: TextOverflow.ellipsis),
            const SizedBox(height: 4),
            StatusChip(status: order.status),
          ],
        ),
        trailing: trailing ?? const Icon(Icons.chevron_right),
        onTap: onTap,
      ),
    );
  }
}
