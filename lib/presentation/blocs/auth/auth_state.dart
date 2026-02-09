part of 'auth_bloc.dart';

sealed class AuthState extends Equatable {
  const AuthState();

  static const AuthState initial = AuthInitial();
  static const AuthState loading = AuthLoading();
  static const AuthState unauthenticated = AuthUnauthenticated();

  static AuthState authenticated(UserEntity user) => AuthAuthenticated(user);
  static AuthState error(String message) => AuthError(message);

  @override
  List<Object?> get props => [];
}

final class AuthInitial extends AuthState {
  const AuthInitial();
}

final class AuthLoading extends AuthState {
  const AuthLoading();
}

final class AuthAuthenticated extends AuthState {
  const AuthAuthenticated(this.user);
  final UserEntity user;

  @override
  List<Object?> get props => [user];
}

final class AuthUnauthenticated extends AuthState {
  const AuthUnauthenticated();
}

final class AuthError extends AuthState {
  const AuthError(this.message);
  final String message;

  @override
  List<Object?> get props => [message];
}
