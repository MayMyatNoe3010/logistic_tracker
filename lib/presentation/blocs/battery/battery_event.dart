part of 'battery_bloc.dart';

sealed class BatteryEvent extends Equatable {
  const BatteryEvent();

  @override
  List<Object?> get props => [];
}

final class BatteryCheckRequested extends BatteryEvent {
  const BatteryCheckRequested();
}

final class BatteryLevelChanged extends BatteryEvent {
  const BatteryLevelChanged(this.level);
  final double level;

  @override
  List<Object?> get props => [level];
}
