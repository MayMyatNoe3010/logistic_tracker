import 'dart:async';
import 'dart:math';

import '../constants/app_constants.dart';
import '../errors/exceptions.dart';

/// Simulates a REST API: latency, failures, and offline mode.
/// No real HTTP; returns mock JSON. Toggle [isOnline] to simulate connectivity.
class FakeApiService {
  FakeApiService({
    this.isOnline = true,
    this.latencyMs = AppConstants.fakeApiLatencyMs,
    this.failureRatePercent = AppConstants.fakeApiFailureRatePercent,
  });

  bool isOnline;
  final int latencyMs;
  final int failureRatePercent;
  final Random _random = Random();

  /// Simulates network call: delay + optional failure.
  Future<Map<String, dynamic>> get(String path) async {
    await _simulateLatency();
    _maybeThrow();
    return _mockResponse(path, method: 'GET');
  }

  Future<Map<String, dynamic>> post(String path, Map<String, dynamic> body) async {
    await _simulateLatency();
    _maybeThrow();
    return _mockResponse(path, method: 'POST', body: body);
  }

  Future<Map<String, dynamic>> put(String path, Map<String, dynamic> body) async {
    await _simulateLatency();
    _maybeThrow();
    return _mockResponse(path, method: 'PUT', body: body);
  }

  Future<void> _simulateLatency() async {
    await Future<void>.delayed(Duration(milliseconds: latencyMs));
  }

  void _maybeThrow() {
    if (!isOnline) throw const NetworkException('Offline');
    if (failureRatePercent > 0 && _random.nextInt(100) < failureRatePercent) {
      if (_random.nextBool()) {
        throw const TimeoutException('Request timeout');
      }
      throw const ServerException('Server error');
    }
  }

  Map<String, dynamic> _mockResponse(String path, {String? method, Map<String, dynamic>? body}) {
    if (path.startsWith('/auth/login')) {
      return _mockLogin(body ?? {});
    }
    if (path.startsWith('/orders')) {
      if (path.contains('assign') && method == 'PUT' && body != null) {
        return _mockOrderAssign(body);
      }
      return _mockOrders(path, method: method, body: body);
    }
    if (path.startsWith('/drivers')) {
      return _mockDrivers(path);
    }
    if (path.startsWith('/locations')) {
      return _mockLocations(path, body: body);
    }
    if (path.startsWith('/routes/optimize')) {
      return _mockRouteOptimize(body ?? {});
    }
    if (path.startsWith('/delivery/status')) {
      return _mockDeliveryStatus(body ?? {});
    }
    return <String, dynamic>{'data': null, 'success': true};
  }

  Map<String, dynamic> _mockLogin(Map<String, dynamic> body) {
    final email = body['email'] as String? ?? '';
    final role = email.contains('admin') ? 'admin' : 'driver';
    return <String, dynamic>{
      'success': true,
      'token': 'fake_jwt_${DateTime.now().millisecondsSinceEpoch}',
      'user': <String, dynamic>{
        'id': role == 'admin' ? 'admin_1' : 'driver_1',
        'email': email.isEmpty ? 'driver@logistic.demo' : email,
        'name': role == 'admin' ? 'Admin User' : 'Driver One',
        'role': role,
      },
    };
  }

  Map<String, dynamic> _mockOrders(String path, {String? method, Map<String, dynamic>? body}) {
    if (method == 'GET') {
      return <String, dynamic>{
        'success': true,
        'orders': _mockOrdersList(),
      };
    }
    if (method == 'PUT' && body != null) {
      return <String, dynamic>{
        'success': true,
        'order': body,
      };
    }
    return <String, dynamic>{'success': true, 'orders': _mockOrdersList()};
  }

  Map<String, dynamic> _mockOrderAssign(Map<String, dynamic> body) {
    final orderId = body['orderId'] as String? ?? '';
    final driverId = body['driverId'] as String? ?? '';
    final orders = _mockOrdersList();
    final match = orders.where((e) => e['id'] == orderId).toList();
    final o = match.isNotEmpty ? match.first : null;
    if (o != null) {
      o['driverId'] = driverId;
      o['status'] = 'assigned';
    }
    return <String, dynamic>{'success': true, 'order': o ?? <String, dynamic>{'id': orderId, 'driverId': driverId, 'status': 'assigned'}};
  }

  List<Map<String, dynamic>> _mockOrdersList() {
    return [
      <String, dynamic>{
        'id': 'ord_1',
        'trackingNumber': 'TRK-001',
        'status': 'assigned',
        'driverId': 'driver_1',
        'pickupAddress': '123 Warehouse St',
        'deliveryAddress': '456 Customer Ave',
        // Yangon downtown area
        'pickupLat': 16.8661,
        'pickupLng': 96.1951,
        'deliveryLat': 16.8720,
        'deliveryLng': 96.2000,
        'eta': DateTime.now().add(const Duration(minutes: 25)).toIso8601String(),
        'createdAt': DateTime.now().subtract(const Duration(hours: 1)).toIso8601String(),
      },
      <String, dynamic>{
        'id': 'ord_2',
        'trackingNumber': 'TRK-002',
        'status': 'in_transit',
        'driverId': 'driver_1',
        'pickupAddress': '789 Depot Rd',
        'deliveryAddress': '321 Client Blvd',
        'pickupLat': 16.8600,
        'pickupLng': 96.1800,
        'deliveryLat': 16.8750,
        'deliveryLng': 96.2100,
        'eta': DateTime.now().add(const Duration(minutes: 15)).toIso8601String(),
        'createdAt': DateTime.now().subtract(const Duration(hours: 2)).toIso8601String(),
      },
      <String, dynamic>{
        'id': 'ord_3',
        'trackingNumber': 'TRK-003',
        'status': 'pending',
        'driverId': null,
        'pickupAddress': '555 Storage Ln',
        'deliveryAddress': '777 Receiver St',
        'pickupLat': 16.8500,
        'pickupLng': 96.1700,
        'deliveryLat': 16.8800,
        'deliveryLng': 96.2200,
        'eta': null,
        'createdAt': DateTime.now().subtract(const Duration(minutes: 30)).toIso8601String(),
      },
    ];
  }

  Map<String, dynamic> _mockDrivers(String path) {
    return <String, dynamic>{
      'success': true,
      'drivers': <Map<String, dynamic>>[
        <String, dynamic>{'id': 'driver_1', 'name': 'Driver One', 'phone': '+1-555-001'},
        <String, dynamic>{'id': 'driver_2', 'name': 'Driver Two', 'phone': '+1-555-002'},
      ],
    };
  }

  Map<String, dynamic> _mockLocations(String path, {Map<String, dynamic>? body}) {
    if (body != null && body['lat'] != null && body['lng'] != null) {
      return <String, dynamic>{'success': true, 'received': true};
    }
    return <String, dynamic>{
      'success': true,
      'locations': <Map<String, dynamic>>[
        <String, dynamic>{
          'driverId': 'driver_1',
          // Randomized points around Yangon center
          'lat': 16.8661 + _random.nextDouble() * 0.02,
          'lng': 96.1951 + _random.nextDouble() * 0.02,
          'timestamp': DateTime.now().toIso8601String(),
        },
      ],
    };
  }

  Map<String, dynamic> _mockRouteOptimize(Map<String, dynamic> body) {
    final waypoints = body['waypoints'] as List<dynamic>? ?? [];
    final points = <Map<String, dynamic>>[];
    if (waypoints.length >= 2) {
      for (var i = 0; i < 10; i++) {
        final t = i / 9.0;
        points.add(<String, dynamic>{
          // Simple straight polyline near Yangon
          'lat': 16.8600 + t * 0.02,
          'lng': 96.1800 + t * 0.02,
        });
      }
    }
    return <String, dynamic>{
      'success': true,
      'polyline': points,
      'etaMinutes': 22,
      'distanceKm': 5.3,
    };
  }

  Map<String, dynamic> _mockDeliveryStatus(Map<String, dynamic> body) {
    final orderId = body['orderId'] as String? ?? '';
    final status = body['status'] as String? ?? 'in_transit';
    final orders = _mockOrdersList();
    final match = orders.where((e) => e['id'] == orderId).toList();
    if (match.isNotEmpty) {
      match.first['status'] = status;
      return <String, dynamic>{'success': true, 'order': match.first};
    }
    return <String, dynamic>{
      'success': true,
      'order': <String, dynamic>{'id': orderId, 'status': status},
    };
  }
}
