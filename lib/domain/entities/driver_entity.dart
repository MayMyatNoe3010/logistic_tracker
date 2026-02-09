import 'package:equatable/equatable.dart';

class DriverEntity extends Equatable {
  const DriverEntity({
    required this.id,
    required this.name,
    this.phone,
  });

  final String id;
  final String name;
  final String? phone;

  @override
  List<Object?> get props => [id, name];
}
