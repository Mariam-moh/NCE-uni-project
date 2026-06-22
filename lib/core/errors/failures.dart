// lib/core/errors/failures.dart
//
// Sealed hierarchy — every call-site is forced by the compiler to handle
// all cases when using an exhaustive switch expression.
//
// Usage in a BLoC:
//
//   result.fold(
//     (failure) => switch (failure) {
//       NetworkFailure()       => emit(OfflineState()),
//       UnauthorisedFailure()  => emit(SessionExpiredState()),
//       SessionExpiredFailure()=> emit(SessionExpiredState()),
//       ForbiddenFailure()     => emit(ErrorState(failure.message)),
//       ServerFailure()        => emit(ErrorState(failure.message)),
//       UnknownFailure()       => emit(ErrorState(failure.message)),
//     },
//     (data) => emit(LoadedState(data)),
//   );

import 'package:equatable/equatable.dart';

sealed class Failure extends Equatable {
  final String message;
  const Failure(this.message);

  @override
  List<Object?> get props => [message];
}

/// No internet, DNS failure, socket closed, or any Dio timeout.
final class NetworkFailure extends Failure {
  const NetworkFailure([super.message = 'No internet connection.']);
}

/// 401 returned by a normal API call — access token missing or expired.
/// AuthInterceptor attempts a silent refresh before this ever reaches a
/// repository; this failure only appears if no refresh token is stored.
final class UnauthorisedFailure extends Failure {
  const UnauthorisedFailure(
      [super.message = 'Session expired. Please log in again.']);
}

/// 401 on POST /auth/login — wrong national ID, password, or role.
final class InvalidCredentialsFailure extends Failure {
  const InvalidCredentialsFailure(
      [super.message = 'Invalid National ID or password.']);
}

/// 403 — authenticated but not permitted to perform this action.
final class ForbiddenFailure extends Failure {
  const ForbiddenFailure(
      [super.message = 'You are not authorised to perform this action.']);
}

/// The refresh token call itself failed (expired / revoked / 401/403).
/// The app must redirect to the login screen — there is no recovery path.
final class SessionExpiredFailure extends Failure {
  const SessionExpiredFailure(
      [super.message = 'Your session has expired. Please log in again.']);
}

/// Any 4xx / 5xx response with a meaningful backend message.
final class ServerFailure extends Failure {
  final int? statusCode;
  const ServerFailure(super.message, {this.statusCode});

  @override
  List<Object?> get props => [message, statusCode];
}

/// Catch-all for truly unexpected errors (JSON parse failure, null pointer, etc.).
final class UnknownFailure extends Failure {
  const UnknownFailure([super.message = 'An unexpected error occurred.']);
}
