import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../blocs/auth/auth_bloc.dart';
import '../routes/app_router.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AuthBloc, AuthState>(
      builder: (context, state) {
        final user = state is AuthAuthenticated ? state.user : null;
        if (user == null) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }
        return Scaffold(
          appBar: AppBar(
            title: const Text('Logistics'),
            automaticallyImplyLeading: false,
            actions: [
              IconButton(
                icon: const Icon(Icons.logout),
                onPressed: () {
                  context.read<AuthBloc>().add(const AuthLogoutRequested());
                  Navigator.of(context).pushReplacementNamed(AppRouter.login);
                },
              ),
            ],
          ),
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Card.outlined(
                child: ListTile(
                  leading: Icon(
                    user.isAdmin ? Icons.admin_panel_settings : Icons.delivery_dining,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                  title: Text(user.name),
                  subtitle: Text(user.email),
                ),
              ),
              const SizedBox(height: 24),
              if (user.isDriver) ...[
                _NavTile(
                  title: 'My Orders',
                  subtitle: 'View and update assigned deliveries',
                  icon: Icons.list_alt,
                  onTap: () => Navigator.of(context).pushNamed(AppRouter.driverOrders),
                ),
                const SizedBox(height: 12),
                _NavTile(
                  title: 'Live Tracking',
                  subtitle: 'Start tracking and see route',
                  icon: Icons.map,
                  onTap: () => Navigator.of(context).pushNamed(AppRouter.tracking),
                ),
              ],
              if (user.isAdmin) ...[
                _NavTile(
                  title: 'All Orders',
                  subtitle: 'Assign orders to drivers',
                  icon: Icons.assignment,
                  onTap: () => Navigator.of(context).pushNamed(AppRouter.adminOrders),
                ),
              ],
            ],
          ),
        );
      },
    );
  }
}

class _NavTile extends StatelessWidget {
  const _NavTile({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        leading: Icon(icon),
        title: Text(title),
        subtitle: Text(subtitle),
        trailing: const Icon(Icons.chevron_right),
        onTap: onTap,
      ),
    );
  }
}
