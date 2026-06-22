// lib/repositories/auth_repository.dart

import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';

import '../core/constants/api_constants.dart';
import '../core/errors/failures.dart';
import '../core/network/dio_client.dart';
import '../core/storage/token_storage.dart';
import '../models/models.dart';

// ─── Interface ────────────────────────────────────────────────────────────────

abstract interface class AuthRepository {
  /// POST /auth/login
  Future<Either<Failure, LoginResponse>> login({
    required String nationalId,
    required String password,
    required UserRole role,
  });

  /// GET /auth/me
  Future<Either<Failure, UserProfile>> getMyProfile();

  /// Clears all stored tokens and ends the local session.
  Future<void> logout();
}

// ─── Implementation ───────────────────────────────────────────────────────────

class AuthRepositoryImpl implements AuthRepository {
  final Dio _dio;
  final TokenStorage _tokenStorage;

  AuthRepositoryImpl({
    required DioClient dioClient,
    required TokenStorage tokenStorage,
  })  : _dio = dioClient.dio,
        _tokenStorage = tokenStorage;

  @override
  Future<Either<Failure, LoginResponse>> login({
    required String nationalId,
    required String password,
    required UserRole role,
  }) async {
    try {
      // POST — isGet omitted (defaults to false), never auto-retried.
      final response = await safeRequest(
        () => _dio.post(
          ApiConstants.login,
          data: {
            'nationalId': nationalId,
            'password':   password,
            'role':       role.apiValue,
          },
        ),
        retryOnNetwork: true,
      );

      final loginResponse = LoginResponse.fromJson(
        response.data as Map<String, dynamic>,
      );

      // Wipe any stale tokens first — the backend does not issue refresh
      // tokens yet, so an old refresh token must not trigger a broken refresh.
      await _tokenStorage.clearTokens();
      await _tokenStorage.saveTokens(
        accessToken:  loginResponse.token,
        refreshToken: loginResponse.refreshToken,
      );

      return Right(loginResponse);
    } on Failure catch (f) {
      return Left(f);
    }
  }

  @override
  Future<Either<Failure, UserProfile>> getMyProfile() async {
    try {
      // GET — eligible for one automatic retry on NetworkFailure.
      final response = await safeRequest(
        () => _dio.get(ApiConstants.me),
        isGet: true,
      );
      return Right(
        UserProfile.fromJson(response.data as Map<String, dynamic>),
      );
    } on Failure catch (f) {
      return Left(f);
    }
  }

  @override
  Future<void> logout() => _tokenStorage.clearTokens();
}
