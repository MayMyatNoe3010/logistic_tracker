import 'package:equatable/equatable.dart';

enum UserRole { admin, driver }

class UserEntity extends Equatable {
  const UserEntity({
    required this.id,
    required this.email,
    required this.name,
    required this.role,
  });

  final String id;
  final String email;
  final String name;
  final UserRole role;

  bool get isAdmin => role == UserRole.admin;
  bool get isDriver => role == UserRole.driver;

  @override
  List<Object?> get props => [id, email, name, role];
}
