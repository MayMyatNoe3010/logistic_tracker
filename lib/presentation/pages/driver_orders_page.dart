import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/order_entity.dart';
import '../blocs/auth/auth_bloc.dart';
import '../blocs/order/order_bloc.dart';
import '../routes/app_router.dart';
import '../widgets/order_list_tile.dart';
import '../widgets/loading_overlay.dart';
import '../widgets/empty_state.dart';

class DriverOrdersPage extends StatefulWidget {
  const DriverOrdersPage({super.key});

  @override
  State<DriverOrdersPage> createState() => _DriverOrdersPageState();
}

class _DriverOrdersPageState extends State<DriverOrdersPage> {
  @override
  void initState() {
    super.initState();
    final userId = context.read<AuthBloc>().state is AuthAuthenticated
        ? (context.read<AuthBloc>().state as AuthAuthenticated).user.id
        : null;
    context.read<OrderBloc>().add(OrderLoadRequested(driverId: userId));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('My Orders')),
      body: BlocConsumer<OrderBloc, OrderState>(
        listener: (context, state) {
          if (state is OrderError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(state.message)),
            );
          }
        },
        builder: (context, state) {
          if (state is OrderLoading) {
            return const Center(child: CircularProgressIndicator());
          }
          if (state is OrderLoaded) {
            final orders = state.orders;
            if (orders.isEmpty) {
              return EmptyState(
                icon: Icons.inbox,
                message: 'No orders assigned',
                subtitle: 'Orders assigned to you will appear here.',
              );
            }
            return RefreshIndicator(
              onRefresh: () async {
                final userId = context.read<AuthBloc>().state is AuthAuthenticated
                    ? (context.read<AuthBloc>().state as AuthAuthenticated).user.id
                    : null;
                context.read<OrderBloc>().add(OrderLoadRequested(driverId: userId));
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
}
