import '../constants/app_constants.dart';

/// Centralizes battery-based decisions. Used by LocationBloc to throttle updates.
/// In production, inject BatteryPlus and read real level; here we use a passed value.
class BatteryUtils {
  BatteryUtils._();

  /// Returns true when battery is considered low; triggers reduced location frequency.
  static bool isLowBattery(double level) => level <= AppConstants.lowBatteryThreshold;

  /// Interval in seconds for location updates based on battery.
  /// Reduces drain when battery is low (fewer GPS wake-ups).
  static int locationUpdateIntervalSeconds(double batteryLevel) {
    return isLowBattery(batteryLevel)
        ? AppConstants.locationUpdateIntervalLowBatterySeconds
        : AppConstants.locationUpdateIntervalSeconds;
  }
}
