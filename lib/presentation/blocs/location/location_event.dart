part of 'location_bloc.dart';

sealed class LocationEvent extends Equatable {
  const LocationEvent();

  @override
  List<Object?> get props => [];
}

final class LocationStartRequested extends LocationEvent {
  const LocationStartRequested({this.driverId, this.batteryLevel = 1.0});
  final String? driverId;
  final double batteryLevel;

  @override
  List<Object?> get props => [driverId, batteryLevel];
}

final class LocationStopRequested extends LocationEvent {
  const LocationStopRequested();
}

final class LocationBatteryLevelChanged extends LocationEvent {
  const LocationBatteryLevelChanged(this.batteryLevel);
  final double batteryLevel;

  @override
  List<Object?> get props => [batteryLevel];
}
