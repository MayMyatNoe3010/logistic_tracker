part of 'location_bloc.dart';

sealed class LocationState extends Equatable {
  const LocationState();

  @override
  List<Object?> get props => [];
}

final class LocationInitial extends LocationState {
  const LocationInitial();
}

final class LocationActive extends LocationState {
  const LocationActive({required this.intervalSeconds, this.isLowBattery = false});
  final int intervalSeconds;
  final bool isLowBattery;

  @override
  List<Object?> get props => [intervalSeconds, isLowBattery];
}
