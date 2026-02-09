import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import '../../domain/entities/location_entity.dart';
import '../../domain/entities/route_entity.dart';

/// OpenStreetMap-based map using flutter_map.
/// Renders current position as a marker and the mocked route as a polyline.
class MapPlaceholder extends StatelessWidget {
  const MapPlaceholder({
    super.key,
    this.currentLocation,
    this.route,
    this.routeLoading = false,
  });

  final LocationEntity? currentLocation;
  final RouteEntity? route;
  final bool routeLoading;

  @override
  Widget build(BuildContext context) {
    final center = _resolveCenter();
    final polyline = _toLatLngList(route?.polyline ?? const []);

    return FlutterMap(
      options: MapOptions(
        initialCenter: center,
        initialZoom: 13,
        interactionOptions: const InteractionOptions(
          flags: InteractiveFlag.all & ~InteractiveFlag.rotate,
        ),
      ),
      children: [
        TileLayer(
          urlTemplate: 'https://{s}.tile.openstreetmap.org/{z}/{x}/{y}.png',
          subdomains: const ['a', 'b', 'c'],
          userAgentPackageName: 'com.logistic.logistic_tracking',
        ),
        if (polyline.isNotEmpty)
          PolylineLayer(
            polylines: [
              Polyline(
                points: polyline,
                color: Theme.of(context).colorScheme.primary,
                strokeWidth: 4,
              ),
            ],
          ),
        if (currentLocation != null)
          MarkerLayer(
            markers: [
              Marker(
                point: LatLng(currentLocation!.lat, currentLocation!.lng),
                width: 40,
                height: 40,
                child: const Icon(Icons.location_pin, color: Colors.red, size: 32),
              ),
            ],
          ),
        if (routeLoading)
          const Positioned(
            top: 16,
            left: 0,
            right: 0,
            child: Center(
              child: Card(
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  child: Text('Loading route...'),
                ),
              ),
            ),
          ),
      ],
    );
  }

  LatLng _resolveCenter() {
    if (currentLocation != null) {
      return LatLng(currentLocation!.lat, currentLocation!.lng);
    }
    if (route != null && route!.polyline.isNotEmpty) {
      final first = route!.polyline.first;
      return LatLng(first.lat, first.lng);
    }
    // Default to Yangon downtown if nothing else is available.
    return const LatLng(16.8661, 96.1951);
  }

  List<LatLng> _toLatLngList(List<LocationEntity> points) {
    return points.map((e) => LatLng(e.lat, e.lng)).toList(growable: false);
  }
}

