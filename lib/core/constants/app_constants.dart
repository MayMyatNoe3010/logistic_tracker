/// Application-wide constants. Keeps magic numbers and strings out of business logic.
class AppConstants {
  AppConstants._();

  // Fake API simulation
  static const int fakeApiLatencyMs = 800;
  static const int fakeApiFailureRatePercent = 5;

  // Location tracking (simulated). In production, WorkManager would drive this.
  static const int locationUpdateIntervalSeconds = 5;
  static const int locationUpdateIntervalLowBatterySeconds = 30;
  static const double lowBatteryThreshold = 0.20;

  // Sync
  static const int syncRetryMaxAttempts = 3;
  static const int syncRetryDelayMs = 2000;

  // Hive box names
  static const String boxOrders = 'orders';
  static const String boxLocationPoints = 'location_points';
  static const String boxPendingUpdates = 'pending_updates';
  static const String boxPreferences = 'preferences';

  // Preference keys
  static const String keyIsOnline = 'is_online';
  static const String keyUserId = 'user_id';
  static const String keyUserRole = 'user_role';
}
