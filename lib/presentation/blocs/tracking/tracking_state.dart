part of 'tracking_bloc.dart';

class TrackingState extends Equatable {
  const TrackingState({
    this.currentLocation,
    this.route,
    this.routeLoading = false,
  });

  final LocationEntity? currentLocation;
  final RouteEntity? route;
  final bool routeLoading;

  static const TrackingState initial = TrackingState();

  TrackingState copyWith({
    LocationEntity? currentLocation,
    RouteEntity? route,
    bool? routeLoading,
  }) {
    return TrackingState(
      currentLocation: currentLocation ?? this.currentLocation,
      route: route ?? this.route,
      routeLoading: routeLoading ?? this.routeLoading,
    );
  }

  @override
  List<Object?> get props => [currentLocation, route, routeLoading];
}
