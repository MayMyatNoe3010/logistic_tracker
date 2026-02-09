part of 'tracking_bloc.dart';

sealed class TrackingEvent extends Equatable {
  const TrackingEvent();

  @override
  List<Object?> get props => [];
}

final class TrackingLocationUpdated extends TrackingEvent {
  const TrackingLocationUpdated(this.location);
  final LocationEntity location;

  @override
  List<Object?> get props => [location];
}

final class TrackingRouteRequested extends TrackingEvent {
  const TrackingRouteRequested(this.waypoints);
  final List<LocationEntity> waypoints;

  @override
  List<Object?> get props => [waypoints];
}

final class TrackingReset extends TrackingEvent {
  const TrackingReset();
}
