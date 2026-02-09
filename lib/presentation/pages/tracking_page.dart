import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/location_entity.dart';
import '../../domain/entities/route_entity.dart';
import '../blocs/auth/auth_bloc.dart';
import '../blocs/order/order_bloc.dart';
import '../blocs/location/location_bloc.dart';
import '../blocs/tracking/tracking_bloc.dart';
import '../blocs/battery/battery_bloc.dart';
import '../widgets/map_placeholder.dart';

class TrackingPage extends StatefulWidget {
  const TrackingPage({super.key});

  @override
  State<TrackingPage> createState() => _TrackingPageState();
}

class _TrackingPageState extends State<TrackingPage> {
  @override
  void initState() {
    super.initState();
    context.read<BatteryBloc>().add(const BatteryCheckRequested());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Live Tracking')),
      body: BlocConsumer<BatteryBloc, BatteryState>(
        listener: (context, batteryState) {
          if (batteryState is BatteryReady && context.mounted) {
            _startOrStopTracking(context, batteryState.level);
          }
        },
        builder: (context, batteryState) {
          final batteryLevel = batteryState is BatteryReady ? batteryState.level : 1.0;
            return BlocListener<LocationBloc, LocationState>(
              listener: (context, locState) {
                if (locState is LocationActive) {
                  context.read<TrackingBloc>().setLocationStream(
                        context.read<LocationBloc>().locationStream,
                      );
                }
              },
              child: BlocBuilder<TrackingBloc, TrackingState>(
              builder: (context, trackingState) {
                final loc = trackingState.currentLocation;
                final route = trackingState.route;
                return Column(
                  children: [
                    Expanded(
                      child: MapPlaceholder(
                        currentLocation: loc,
                        route: route,
                        routeLoading: trackingState.routeLoading,
                      ),
                    ),
                    _TrackingInfoBar(
                      location: loc,
                      route: route,
                      batteryLevel: batteryLevel,
                    ),
                    _TrackingControls(
                      batteryLevel: batteryLevel,
                    ),
                  ],
                );
              },
            ),
            );
        },
      ),
    );
  }

  void _startOrStopTracking(BuildContext context, double batteryLevel) {
    final locState = context.read<LocationBloc>().state;
    if (locState is! LocationActive) {
      final userId = context.read<AuthBloc>().state is AuthAuthenticated
          ? (context.read<AuthBloc>().state as AuthAuthenticated).user.id
          : null;
      context.read<LocationBloc>().add(LocationStartRequested(
            driverId: userId,
            batteryLevel: batteryLevel,
          ));
      context.read<TrackingBloc>().setLocationStream(
            context.read<LocationBloc>().locationStream,
          );
      _requestRouteIfNeeded(context);
    }
  }

  void _requestRouteIfNeeded(BuildContext context) {
    final orders = context.read<OrderBloc>().state;
    if (orders is OrderLoaded && orders.orders.isNotEmpty) {
      final first = orders.orders.first;
      final waypoints = <LocationEntity>[];
      if (first.pickupLat != null && first.pickupLng != null) {
        waypoints.add(LocationEntity(lat: first.pickupLat!, lng: first.pickupLng!));
      }
      if (first.deliveryLat != null && first.deliveryLng != null) {
        waypoints.add(LocationEntity(lat: first.deliveryLat!, lng: first.deliveryLng!));
      }
      if (waypoints.length >= 2) {
        context.read<TrackingBloc>().add(TrackingRouteRequested(waypoints));
      }
    }
  }
}

class _TrackingInfoBar extends StatelessWidget {
  const _TrackingInfoBar({
    this.location,
    this.route,
    required this.batteryLevel,
  });

  final LocationEntity? location;
  final RouteEntity? route;
  final double batteryLevel;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      color: Theme.of(context).colorScheme.surfaceContainerHighest,
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                if (location != null)
                  Text(
                    'Lat: ${location!.lat.toStringAsFixed(5)}, Lng: ${location!.lng.toStringAsFixed(5)}',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                if (route != null)
                  Text(
                    'ETA: ${route!.etaMinutes ?? 0} min • ${route!.distanceKm?.toStringAsFixed(1) ?? 0} km',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
              ],
            ),
          ),
          Icon(
            Icons.battery_charging_full,
            size: 28,
            color: batteryLevel <= 0.2 ? Colors.red : null,
          ),
          const SizedBox(width: 4),
          Text('${(batteryLevel * 100).toInt()}%'),
        ],
      ),
    );
  }
}

class _TrackingControls extends StatelessWidget {
  const _TrackingControls({required this.batteryLevel});

  final double batteryLevel;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<LocationBloc, LocationState>(
      builder: (context, locState) {
        final isActive = locState is LocationActive;
        return Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Expanded(
                child: FilledButton.icon(
                  onPressed: isActive
                      ? () => context.read<LocationBloc>().add(const LocationStopRequested())
                      : () => context.read<LocationBloc>().add(LocationStartRequested(
                            batteryLevel: batteryLevel,
                          )),
                  icon: Icon(isActive ? Icons.stop : Icons.play_arrow),
                  label: Text(isActive ? 'Stop Tracking' : 'Start Tracking'),
                ),
              ),
            ],
          ),
        );
  },
    );
  }
}
