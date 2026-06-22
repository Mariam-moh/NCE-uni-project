// lib/blocs/auth/auth_bloc.dart
//
// Change from previous version:
//   Added AuthSessionExpired state, emitted when the network layer reports
//   a SessionExpiredFailure (refresh token expired / revoked).
//   The login screen listens for this state to redirect and show a message.

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/errors/failures.dart';
import '../../../models/models.dart';
import '../../../repositories/auth_repository.dart';

// ─── Events ──────────────────────────────────────────────────────────────────

sealed class AuthEvent extends Equatable {
  const AuthEvent();
  @override
  List<Object?> get props => [];
}

final class AuthLoginRequested extends AuthEvent {
  final String   nationalId;
  final String   password;
  final UserRole role;
  const AuthLoginRequested({
    required this.nationalId,
    required this.password,
    required this.role,
  });
  @override
  List<Object?> get props => [nationalId, password, role];
}

final class AuthLogoutRequested extends AuthEvent {
  const AuthLogoutRequested();
}

final class AuthProfileFetchRequested extends AuthEvent {
  const AuthProfileFetchRequested();
}

/// Clears error / session-expired state on the login screen.
final class AuthResetRequested extends AuthEvent {
  const AuthResetRequested();
}

// ─── States ──────────────────────────────────────────────────────────────────

sealed class AuthState extends Equatable {
  const AuthState();
  @override
  List<Object?> get props => [];
}

final class AuthInitial        extends AuthState {}
final class AuthLoading        extends AuthState {}
final class AuthUnauthenticated extends AuthState {}

final class AuthAuthenticated extends AuthState {
  final UserProfile user;
  const AuthAuthenticated(this.user);
  @override
  List<Object?> get props => [user];
}

final class AuthFailureState extends AuthState {
  final String message;
  const AuthFailureState(this.message);
  @override
  List<Object?> get props => [message];
}

/// Emitted when the refresh token is expired / revoked.
/// The UI should navigate to the login screen and show an appropriate message.
final class AuthSessionExpired extends AuthState {
  const AuthSessionExpired();
}

// ─── Bloc ────────────────────────────────────────────────────────────────────

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  final AuthRepository _authRepository;

  AuthBloc({required AuthRepository authRepository})
      : _authRepository = authRepository,
        super(AuthInitial()) {
    on<AuthLoginRequested>(_onLogin);
    on<AuthProfileFetchRequested>(_onFetchProfile);
    on<AuthLogoutRequested>(_onLogout);
    on<AuthResetRequested>(_onReset);
  }

  Future<void> _onLogin(
    AuthLoginRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(AuthLoading());
    final result = await _authRepository.login(
      nationalId: event.nationalId,
      password:   event.password,
      role:       event.role,
    );
    result.fold(
      (failure) => emit(AuthFailureState(failure.message)),
      (loginResponse) => emit(AuthAuthenticated(loginResponse.user)),
    );
  }

  Future<void> _onFetchProfile(
    AuthProfileFetchRequested event,
    Emitter<AuthState> emit,
  ) async {
    final wasAuthenticated = state is AuthAuthenticated;
    if (!wasAuthenticated) emit(AuthLoading());

    final result = await _authRepository.getMyProfile();
    result.fold(
      (failure) {
        final sessionLost = failure is SessionExpiredFailure ||
            failure is UnauthorisedFailure;
        if (sessionLost) {
          // Splash restore → silent login screen. Active session → expired.
          emit(wasAuthenticated
              ? const AuthSessionExpired()
              : AuthUnauthenticated());
        } else {
          emit(AuthFailureState(failure.message));
        }
      },
      (user) => emit(AuthAuthenticated(user)),
    );
  }

  void _onReset(AuthResetRequested event, Emitter<AuthState> emit) {
    emit(AuthUnauthenticated());
  }

  Future<void> _onLogout(
    AuthLogoutRequested event,
    Emitter<AuthState> emit,
  ) async {
    await _authRepository.logout();
    emit(AuthUnauthenticated());
  }
}
