import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:battery_plus/battery_plus.dart';

part 'battery_event.dart';
part 'battery_state.dart';

/// Reports battery level for UI and for LocationBloc throttling.
/// Uses battery_plus; on unsupported platforms level is 1.0.
class BatteryBloc extends Bloc<BatteryEvent, BatteryState> {
  BatteryBloc({Battery? battery}) : _battery = battery ?? Battery(), super(const BatteryInitial()) {
    on<BatteryCheckRequested>(_onCheckRequested);
    on<BatteryLevelChanged>(_onLevelChanged);
  }

  final Battery _battery;
  StreamSubscription<BatteryState>? _sub;

  Future<void> _onCheckRequested(BatteryCheckRequested event, Emitter<BatteryState> emit) async {
    emit(const BatteryLoading());
    try {
      final level = await _battery.batteryLevel;
      emit(BatteryReady(level / 100.0));
    } catch (_) {
      emit(const BatteryReady(1.0));
    }
  }

  void _onLevelChanged(BatteryLevelChanged event, Emitter<BatteryState> emit) {
    emit(BatteryReady(event.level));
  }

  /// Start listening to battery level (e.g. when app resumes).
  void startListening() {
    _sub?.cancel();
    _battery.onBatteryStateChanged.listen((_) async {
      final level = await _battery.batteryLevel;
      add(BatteryLevelChanged(level / 100.0));
    });
  }

  @override
  Future<void> close() {
    _sub?.cancel();
    return super.close();
  }
}
