import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';

import '../../../core/utils/battery_utils.dart';
import '../../../domain/entities/location_entity.dart';
import '../../../domain/repositories/location_repository.dart';

part 'location_event.dart';
part 'location_state.dart';

/// Controls simulated GPS updates. Interval is throttled by battery level.
/// In production, WorkManager would be registered here; location stream from platform channel.
class LocationBloc extends Bloc<LocationEvent, LocationState> {
  LocationBloc(this._repository) : super(const LocationInitial()) {
    on<LocationStartRequested>(_onStartRequested);
    on<LocationStopRequested>(_onStopRequested);
    on<LocationBatteryLevelChanged>(_onBatteryLevelChanged);
  }

  final LocationRepository _repository;
  double _batteryLevel = 1.0;
  String? _driverId;

  Stream<LocationEntity> get locationStream => _repository.getLocationUpdates();

  void _onStartRequested(LocationStartRequested event, Emitter<LocationState> emit) {
    _driverId = event.driverId;
    _batteryLevel = event.batteryLevel;
    final intervalSec = BatteryUtils.locationUpdateIntervalSeconds(_batteryLevel);
    final isLowBattery = BatteryUtils.isLowBattery(_batteryLevel);

    _repository.startSimulatedUpdates(
      interval: Duration(seconds: intervalSec),
      driverId: _driverId,
    );

    emit(LocationActive(
      intervalSeconds: intervalSec,
      isLowBattery: isLowBattery,
    ));
  }

  void _onStopRequested(LocationStopRequested event, Emitter<LocationState> emit) {
    _repository.stopSimulatedUpdates();
    emit(const LocationInitial());
  }

  void _onBatteryLevelChanged(LocationBatteryLevelChanged event, Emitter<LocationState> emit) {
    _batteryLevel = event.batteryLevel;
    final current = state;
    if (current is LocationActive) {
      final intervalSec = BatteryUtils.locationUpdateIntervalSeconds(_batteryLevel);
      final isLowBattery = BatteryUtils.isLowBattery(_batteryLevel);
      _repository.startSimulatedUpdates(
        interval: Duration(seconds: intervalSec),
        driverId: _driverId,
      );
      emit(LocationActive(
        intervalSeconds: intervalSec,
        isLowBattery: isLowBattery,
      ));
    }
  }
}
