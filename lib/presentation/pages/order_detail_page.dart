import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/order_entity.dart';
import '../blocs/order/order_bloc.dart';
import '../routes/app_router.dart';
import '../widgets/status_chip.dart';

class OrderDetailPage extends StatelessWidget {
  const OrderDetailPage({super.key, required this.orderId});

  final String orderId;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Order $orderId')),
      body: BlocBuilder<OrderBloc, OrderState>(
        buildWhen: (prev, curr) =>
            curr is OrderLoaded && curr.orders.any((o) => o.id == orderId),
        builder: (context, state) {
          if (state is! OrderLoaded) {
            return const Center(child: CircularProgressIndicator());
          }
          OrderEntity? order;
          for (final o in state.orders) {
            if (o.id == orderId) {
              order = o;
              break;
            }
          }
          if (order == null) {
            return const Center(child: Text('Order not found'));
          }
          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                StatusChip(status: order.status),
                const SizedBox(height: 16),
                _Section(
                  title: 'Tracking',
                  child: Text(order.trackingNumber, style: Theme.of(context).textTheme.titleMedium),
                ),
                _Section(
                  title: 'Pickup',
                  child: Text(order.pickupAddress),
                ),
                _Section(
                  title: 'Delivery',
                  child: Text(order.deliveryAddress),
                ),
                if (order.eta != null)
                  _Section(
                    title: 'ETA',
                    child: Text(order.eta!.toIso8601String()),
                  ),
                const SizedBox(height: 24),
                if (_canUpdateStatus(order))
                  Wrap(
                    spacing: 8,
                    alignment: WrapAlignment.end,
                    children: _nextStatuses(order.status)
                        .map((s) => ElevatedButton(
                              onPressed: () => _updateStatus(context, s),
                              child: Text(_statusLabel(s)),
                            ))
                        .toList(),
                  ),
                const SizedBox(height: 16),
                OutlinedButton.icon(
                  onPressed: () => Navigator.of(context).pushNamed(AppRouter.tracking),
                  icon: const Icon(Icons.map),
                  label: const Text('View on Map'),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  bool _canUpdateStatus(OrderEntity order) {
    return order.status != OrderStatus.delivered && order.status != OrderStatus.failed;
  }

  List<OrderStatus> _nextStatuses(OrderStatus current) {
    switch (current) {
      case OrderStatus.assigned:
        return [OrderStatus.pickedUp];
      case OrderStatus.pickedUp:
        return [OrderStatus.inTransit];
      case OrderStatus.inTransit:
        return [OrderStatus.delivered, OrderStatus.failed];
      default:
        return [];
    }
  }

  String _statusLabel(OrderStatus s) {
    switch (s) {
      case OrderStatus.pickedUp:
        return 'Picked Up';
      case OrderStatus.inTransit:
        return 'In Transit';
      case OrderStatus.delivered:
        return 'Delivered';
      case OrderStatus.failed:
        return 'Failed';
      default:
        return s.name;
    }
  }

  void _updateStatus(BuildContext context, OrderStatus status) {
    context.read<OrderBloc>().add(OrderStatusUpdateRequested(orderId: orderId, status: status));
  }
}

class _Section extends StatelessWidget {
  const _Section({required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: Theme.of(context).textTheme.titleSmall?.copyWith(
                  color: Theme.of(context).colorScheme.primary,
                ),
          ),
          const SizedBox(height: 4),
          child,
        ],
      ),
    );
  }
}
