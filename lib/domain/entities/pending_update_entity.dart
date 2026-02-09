import 'package:equatable/equatable.dart';

/// Represents a change made offline that must be synced when back online.
enum PendingUpdateType { orderStatus, location, assignment }

class PendingUpdateEntity extends Equatable {
  const PendingUpdateEntity({
    required this.id,
    required this.type,
    required this.payload,
    required this.createdAt,
  });

  final String id;
  final PendingUpdateType type;
  final Map<String, dynamic> payload;
  final DateTime createdAt;

  @override
  List<Object?> get props => [id, type, createdAt];
}
