import 'package:equatable/equatable.dart';

class LocationEntity extends Equatable {
  const LocationEntity({
    required this.lat,
    required this.lng,
    this.timestamp,
    this.driverId,
  });

  final double lat;
  final double lng;
  final DateTime? timestamp;
  final String? driverId;

  @override
  List<Object?> get props => [lat, lng, timestamp];
}
