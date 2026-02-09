import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';

import '../../../domain/entities/location_entity.dart';
import '../../../domain/entities/route_entity.dart';
import '../../../domain/usecases/route_optimize.dart';

part 'tracking_event.dart';
part 'tracking_state.dart';

/// Manages current location, route polyline, and ETA for the active delivery.
/// Listens to location updates from outside (LocationBloc) and fetches mock route.
class TrackingBloc extends Bloc<TrackingEvent, TrackingState> {
  TrackingBloc({required RouteOptimize routeOptimizeUseCase})
      : _routeOptimize = routeOptimizeUseCase,
        super(TrackingState.initial) {
    on<TrackingLocationUpdated>(_onLocationUpdated);
    on<TrackingRouteRequested>(_onRouteRequested);
    on<TrackingReset>(_onReset);
  }

  final RouteOptimize _routeOptimize;
  StreamSubscription<LocationEntity>? _locationSub;

  void setLocationStream(Stream<LocationEntity> stream) {
    _locationSub?.cancel();
    _locationSub = stream.listen((loc) => add(TrackingLocationUpdated(loc)));
  }

  @override
  Future<void> close() {
    _locationSub?.cancel();
    return super.close();
  }

  void _onLocationUpdated(TrackingLocationUpdated event, Emitter<TrackingState> emit) {
    emit(state.copyWith(currentLocation: event.location));
  }

  Future<void> _onRouteRequested(TrackingRouteRequested event, Emitter<TrackingState> emit) async {
    if (event.waypoints.length < 2) return;
    emit(state.copyWith(routeLoading: true));
    try {
      final route = await _routeOptimize(event.waypoints);
      emit(state.copyWith(
        route: route,
        routeLoading: false,
      ));
    } catch (_) {
      emit(state.copyWith(routeLoading: false));
    }
  }

  void _onReset(TrackingReset event, Emitter<TrackingState> emit) {
    emit(TrackingState.initial);
  }
}
