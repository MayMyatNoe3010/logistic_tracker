import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';

import '../../../domain/entities/user_entity.dart';
import '../../../domain/usecases/auth_get_current_user.dart';
import '../../../domain/usecases/auth_login.dart';
import '../../../domain/usecases/auth_logout.dart';

part 'auth_event.dart';
part 'auth_state.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  AuthBloc({
    required AuthLogin loginUseCase,
    required AuthLogout logoutUseCase,
    required AuthGetCurrentUser getCurrentUserUseCase,
  })  : _login = loginUseCase,
        _logout = logoutUseCase,
        _getCurrentUser = getCurrentUserUseCase,
        super(AuthState.initial) {
    on<AuthCheckRequested>(_onAuthCheckRequested);
    on<AuthLoginRequested>(_onLoginRequested);
    on<AuthLogoutRequested>(_onLogoutRequested);
  }

  final AuthLogin _login;
  final AuthLogout _logout;
  final AuthGetCurrentUser _getCurrentUser;

  Future<void> _onAuthCheckRequested(AuthCheckRequested event, Emitter<AuthState> emit) async {
    emit(AuthState.loading);
    final user = await _getCurrentUser();
    if (user != null) {
      emit(AuthState.authenticated(user));
    } else {
      emit(AuthState.unauthenticated);
    }
  }

  Future<void> _onLoginRequested(AuthLoginRequested event, Emitter<AuthState> emit) async {
    emit(AuthState.loading);
    final user = await _login(event.email, event.password);
    if (user != null) {
      emit(AuthState.authenticated(user));
    } else {
      emit(AuthState.unauthenticated);
      emit(AuthState.error('Invalid credentials'));
    }
  }

  Future<void> _onLogoutRequested(AuthLogoutRequested event, Emitter<AuthState> emit) async {
    await _logout();
    emit(AuthState.unauthenticated);
  }
}
