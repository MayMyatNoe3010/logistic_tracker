import 'package:equatable/equatable.dart';

import 'location_entity.dart';

class RouteEntity extends Equatable {
  const RouteEntity({
    required this.polyline,
    this.etaMinutes,
    this.distanceKm,
  });

  final List<LocationEntity> polyline;
  final int? etaMinutes;
  final double? distanceKm;

  @override
  List<Object?> get props => [polyline, etaMinutes, distanceKm];
}
