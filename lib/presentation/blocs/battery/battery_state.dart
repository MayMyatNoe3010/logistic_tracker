part of 'battery_bloc.dart';

sealed class BatteryState extends Equatable {
  const BatteryState();

  @override
  List<Object?> get props => [];
}

final class BatteryInitial extends BatteryState {
  const BatteryInitial();
}

final class BatteryLoading extends BatteryState {
  const BatteryLoading();
}

final class BatteryReady extends BatteryState {
  const BatteryReady(this.level);
  final double level;

  bool get isLow => level <= 0.2;

  @override
  List<Object?> get props => [level];
}
