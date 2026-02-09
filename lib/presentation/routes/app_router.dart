import 'package:flutter/material.dart';

import '../pages/login_page.dart';
import '../pages/home_page.dart';
import '../pages/driver_orders_page.dart';
import '../pages/admin_orders_page.dart';
import '../pages/order_detail_page.dart';
import '../pages/tracking_page.dart';

class AppRouter {
  AppRouter._();

  static const String login = '/login';
  static const String home = '/home';
  static const String driverOrders = '/driver/orders';
  static const String adminOrders = '/admin/orders';
  static const String orderDetail = '/order/:id';
  static const String tracking = '/tracking';

  static Route<dynamic> onGenerateRoute(RouteSettings settings) {
    switch (settings.name) {
      case login:
        return MaterialPageRoute<void>(builder: (_) => const LoginPage());
      case home:
        return MaterialPageRoute<void>(builder: (_) => const HomePage());
      case driverOrders:
        return MaterialPageRoute<void>(builder: (_) => const DriverOrdersPage());
      case adminOrders:
        return MaterialPageRoute<void>(builder: (_) => const AdminOrdersPage());
      case tracking:
        return MaterialPageRoute<void>(builder: (_) => const TrackingPage());
      case orderDetail:
        final id = settings.arguments as String? ?? '';
        return MaterialPageRoute<void>(builder: (_) => OrderDetailPage(orderId: id));
      default:
        return MaterialPageRoute<void>(
          builder: (_) => Scaffold(
            body: Center(child: Text('No route for ${settings.name}')),
          ),
        );
    }
  }
}
