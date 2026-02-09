import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/order_entity.dart';
import '../../domain/entities/driver_entity.dart';
import '../blocs/order/order_bloc.dart';
import '../routes/app_router.dart';
import '../widgets/order_list_tile.dart';
import '../widgets/empty_state.dart';
import '../widgets/assign_driver_dialog.dart';

class AdminOrdersPage extends StatefulWidget {
  const AdminOrdersPage({super.key});

  @override
  State<AdminOrdersPage> createState() => _AdminOrdersPageState();
}

class _AdminOrdersPageState extends State<AdminOrdersPage> {
  @override
  void initState() {
    super.initState();
    context.read<OrderBloc>().add(const OrderLoadRequested());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('All Orders')),
      body: BlocBuilder<OrderBloc, OrderState>(
        builder: (context, state) {
          if (state is OrderLoading) {
            return const Center(child: CircularProgressIndicator());
          }
          if (state is OrderLoaded) {
            final orders = state.orders;
            if (orders.isEmpty) {
              return EmptyState(
                icon: Icons.inbox,
                message: 'No orders',
                subtitle: 'Orders will appear here.',
              );
            }
            return RefreshIndicator(
              onRefresh: () async {
                context.read<OrderBloc>().add(const OrderLoadRequested());
              },
              child: ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: orders.length,
                itemBuilder: (context, index) {
                  final order = orders[index];
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: OrderListTile(
                      order: order,
                      onTap: () => Navigator.of(context).pushNamed(
                        AppRouter.orderDetail,
                        arguments: order.id,
                      ),
                      trailing: order.status == OrderStatus.pending
                          ? IconButton(
                              icon: const Icon(Icons.person_add),
                              onPressed: () => _showAssignDialog(context, order),
                            )
                          : null,
                    ),
                  );
                },
              ),
            );
          }
          return const SizedBox.shrink();
        },
      ),
    );
  }

  Future<void> _showAssignDialog(BuildContext context, OrderEntity order) async {
    final drivers = await _loadDrivers(context);
    if (!context.mounted) return;
    final driver = await showDialog<DriverEntity>(
      context: context,
      builder: (ctx) => AssignDriverDialog(drivers: drivers),
    );
    if (driver != null && context.mounted) {
      context.read<OrderBloc>().add(OrderAssignRequested(
            orderId: order.id,
            driverId: driver.id,
          ));
    }
  }

  Future<List<DriverEntity>> _loadDrivers(BuildContext context) async {
    // In a full app we'd have a DriverBloc or use case here. For demo we use mock.
    return [
      const DriverEntity(id: 'driver_1', name: 'Driver One', phone: '+1-555-001'),
      const DriverEntity(id: 'driver_2', name: 'Driver Two', phone: '+1-555-002'),
    ];
  }
}
