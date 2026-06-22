// lib/core/network/dio_client.dart
//
// ┌─────────────────────────────────────────────────────────────────────────┐
// │  Interceptor pipeline — request direction (top → bottom)                │
// │                                                                         │
// │   AuthInterceptor     — attaches Bearer; owns the 401-refresh-retry     │
// │   EnvelopeInterceptor — unwraps { success, data, message }              │
// │   PrettyDioLogger     — console output (debug only)                     │
// │                                                                         │
// │  Response / error direction is bottom → top (reverse order).           │
// │  The AuthInterceptor therefore sees errors LAST, which is correct:      │
// │  EnvelopeInterceptor runs first on the error path and can safely        │
// │  leave 4xx bodies untouched, then AuthInterceptor catches 401.          │
// └─────────────────────────────────────────────────────────────────────────┘

import 'dart:async';

import 'package:dio/dio.dart';
import 'package:pretty_dio_logger/pretty_dio_logger.dart';

import '../constants/api_constants.dart';
import '../errors/failures.dart';
import '../storage/token_storage.dart';

// ─── DioClient ────────────────────────────────────────────────────────────────

class DioClient {
  late final Dio _dio;

  DioClient({required TokenStorage tokenStorage}) {
    _dio = Dio(
      BaseOptions(
        baseUrl:        ApiConstants.baseUrl,
        connectTimeout: const Duration(seconds: 30),
        receiveTimeout: const Duration(seconds: 30),
        headers:        {'Content-Type': 'application/json'},
      ),
    );

    _dio.interceptors.addAll([
      AuthInterceptor(tokenStorage: tokenStorage, dio: _dio),
      EnvelopeInterceptor(),
      PrettyDioLogger(
        requestHeader: true,
        requestBody:   true,
        responseBody:  true,
        error:         true,
        compact:       true,
      ),
    ]);
  }

  Dio get dio => _dio;
}

// ─── AuthInterceptor ──────────────────────────────────────────────────────────
//
// Responsibilities
// ─────────────────
// 1. Attach "Authorization: Bearer <token>" to every non-public request.
//    Public paths (login, refresh) are identified via ApiConstants.publicPaths
//    — no token header, no interference.
//
// 2. On 401:
//    a. Detect that this is not a retry and not a public path.
//    b. Call _refreshAccessToken() which fires ONE refresh HTTP call.
//    c. Any other requests that also 401 during the refresh window share
//       the same in-flight Future (_refreshFuture) via the refresh-lock,
//       so the backend never receives duplicate refresh calls.
//    d. On refresh success → update cache + disk, then re-fire the original
//       request with the new token (marked with extra['_retry'] = true).
//    e. On refresh failure → clear all tokens, inject SessionExpiredFailure
//       so the BLoC can navigate to the login screen.
//
// Thread safety
// ─────────────
// _refreshFuture is set before the async refresh call and cleared in
// whenComplete(), so concurrent 401s always await the same Future.
// Dart's event loop is single-threaded, so the null-check + assignment
// is atomic from the Dart perspective.

class AuthInterceptor extends Interceptor {
  final TokenStorage _tokenStorage;
  final Dio _dio;

  /// Shared refresh future — null when no refresh is in flight.
  Future<String?>? _refreshFuture;

  AuthInterceptor({
    required TokenStorage tokenStorage,
    required Dio dio,
  })  : _tokenStorage = tokenStorage,
        _dio = dio;

  // ── onRequest ─────────────────────────────────────────────────────────────

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    // Public paths (login, refresh) need no token.
    if (_isPublicPath(options.path)) {
      return handler.next(options);
    }

    final token = await _tokenStorage.getAccessToken();
    if (token != null && token.isNotEmpty) {
      options.headers['Authorization'] = 'Bearer $token';
    }
    handler.next(options);
  }

  // ── onError ───────────────────────────────────────────────────────────────

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    final statusCode = err.response?.statusCode;
    final options    = err.requestOptions;

    // Only handle 401 Unauthorized.
    if (statusCode != 401) return handler.next(err);

    // Never retry a public path — would cause infinite loop on bad credentials.
    if (_isPublicPath(options.path)) return handler.next(err);

    // Never retry a request that is already a retry (loop guard).
    if (options.extra['_retry'] == true) return handler.next(err);

    // ── Attempt silent token refresh ─────────────────────────────────────
    try {
      final newToken = await _refreshAccessToken();

      if (newToken == null) {
        // No refresh token stored — cannot recover.
        await _tokenStorage.clearTokens();
        return handler.reject(_sessionExpiredError(options));
      }

      // Re-fire the original request with the new access token.
      final retryOptions = options
        ..headers['Authorization'] = 'Bearer $newToken'
        ..extra['_retry'] = true;       // prevent a second retry on this request

      final retryResponse = await _dio.fetch(retryOptions);
      return handler.resolve(retryResponse);

    } on DioException {
      // The /auth/refresh call itself failed (4xx/5xx/network).
      await _tokenStorage.clearTokens();
      return handler.reject(_sessionExpiredError(options));
    } catch (_) {
      await _tokenStorage.clearTokens();
      return handler.reject(_sessionExpiredError(options));
    }
  }

  // ── Private helpers ───────────────────────────────────────────────────────

  bool _isPublicPath(String path) => ApiConstants.publicPaths.contains(path);

  /// Returns the new access token, or null if the refresh token is absent.
  ///
  /// If a refresh is already in-flight, awaits that same future instead of
  /// spawning a duplicate HTTP call (concurrent-401 safety).
  Future<String?> _refreshAccessToken() {
    _refreshFuture ??= _doRefresh()
        .whenComplete(() => _refreshFuture = null);
    return _refreshFuture!;
  }

  Future<String?> _doRefresh() async {
    final refreshToken = await _tokenStorage.getRefreshToken();
    if (refreshToken == null || refreshToken.isEmpty) return null;

    // Backend may not expose /auth/refresh yet — skip the HTTP call so a
    // stale refresh token cannot block a fresh login after session expiry.
    try {
      final bare = Dio(
        BaseOptions(
          baseUrl:        ApiConstants.baseUrl,
          connectTimeout: const Duration(seconds: 30),
          receiveTimeout: const Duration(seconds: 30),
          headers:        {'Content-Type': 'application/json'},
        ),
      );

      final response = await bare.post(
        ApiConstants.refresh,
        data: {'refreshToken': refreshToken},
      );

      // The refresh endpoint returns the full envelope:
      //   { success: true, data: { token: "...", refreshToken?: "..." } }
      // We unwrap manually here since EnvelopeInterceptor is not on this bare client.
      final body = response.data;
      final Map<String, dynamic> payload;

      if (body is Map<String, dynamic> && body.containsKey('data')) {
        payload = body['data'] as Map<String, dynamic>;
      } else if (body is Map<String, dynamic>) {
        payload = body;
      } else {
        return null;
      }

      final newAccess  = payload['token']        as String?;
      final newRefresh = payload['refreshToken'] as String?;

      if (newAccess == null || newAccess.isEmpty) return null;

      await _tokenStorage.saveTokens(
        accessToken:  newAccess,
        refreshToken: newRefresh, // null means "leave existing refresh token"
      );

      return newAccess;
    } on DioException catch (e) {
      // 404 = endpoint not deployed; treat as "no refresh support".
      if (e.response?.statusCode == 404) return null;
      rethrow;
    }
  }

  DioException _sessionExpiredError(RequestOptions options) => DioException(
        requestOptions: options,
        type:  DioExceptionType.badResponse,
        error: const SessionExpiredFailure(),
      );
}

// ─── EnvelopeInterceptor ──────────────────────────────────────────────────────
//
// The NCE backend wraps every success response as:
//   { "success": true, "data": <payload>, "message": "..." }
//
// This interceptor strips the envelope before any repository sees the body,
// so fromJson() methods work directly on the payload.
//
// Edge cases handled:
//   • Body is not a Map → passed through unchanged (e.g. plain string).
//   • Map has no "data" key → passed through (non-standard endpoint).
//   • "data" is explicitly null → passed through to avoid NPEs in fromJson.
//   • "message" is preserved as "_message" inside Map payloads so that
//     repositories can optionally surface it as a success toast.

class EnvelopeInterceptor extends Interceptor {
  @override
  void onResponse(Response response, ResponseInterceptorHandler handler) {
    final body = response.data;

    if (body is Map<String, dynamic> && body.containsKey('data')) {
      final payload = body['data'];

      if (payload != null) {
        // Stash the top-level message in case a repo wants to show it.
        if (payload is Map<String, dynamic> && body.containsKey('message')) {
          payload['_message'] = body['message'];
        }
        response.data = payload;
      }
      // payload == null → leave response.data as-is (full body) so callers
      // can decide whether null data is an error.
    }

    handler.next(response);
  }
}

// ─── safeRequest ─────────────────────────────────────────────────────────────
//
// Wraps every Dio call in a typed error boundary.  All repository methods
// call this instead of calling Dio directly.
//
// Retry policy:
//   • GET (isGet: true)  — retried once on NetworkFailure (transient drop).
//   • POST / PUT / PATCH — never auto-retried (not idempotent).
//   • Token-refresh retry is handled inside AuthInterceptor — transparent
//     to all safeRequest callers.

Future<T> safeRequest<T>(
  Future<T> Function() call, {
  bool isGet = false,
  bool retryOnNetwork = false,
}) async {
  try {
    return await call();
  } on DioException catch (e) {
    final failure = _mapDioException(e);
    if ((isGet || retryOnNetwork) && failure is NetworkFailure) {
      // One automatic retry for transient network blips.
      try {
        return await call();
      } on DioException catch (retryErr) {
        throw _mapDioException(retryErr);
      }
    }
    throw failure;
  } catch (e) {
    // Re-throw Failure subclasses that arrive from AuthInterceptor.
    if (e is Failure) rethrow;
    throw const UnknownFailure();
  }
}

// ─── DioException → Failure mapper ───────────────────────────────────────────

Failure _mapDioException(DioException e) {
  // SessionExpiredFailure is injected by AuthInterceptor via e.error.
  if (e.error is Failure) return e.error as Failure;

  // Timeouts and connectivity errors — use specific messages (not generic "no internet").
  return switch (e.type) {
    DioExceptionType.connectionTimeout => const NetworkFailure(
        'Connection timed out. The server is taking too long to respond. '
        'Try again or switch between Wi‑Fi and mobile data.',
      ),
    DioExceptionType.receiveTimeout => const NetworkFailure(
        'Server response timed out. Please try again.',
      ),
    DioExceptionType.sendTimeout => const NetworkFailure(
        'Request timed out. Please try again.',
      ),
    DioExceptionType.connectionError => const NetworkFailure(
        'Cannot reach the server. Check your internet connection and try again.',
      ),
    DioExceptionType.unknown => const NetworkFailure(
        'Network error. Check your connection or try switching Wi‑Fi / mobile data.',
      ),
    _ => _mapHttpFailure(e),
  };
}

Failure _mapHttpFailure(DioException e) {
  final statusCode = e.response?.statusCode;
  final message    = _extractMessage(e.response?.data);
  final path       = e.requestOptions.path;

  return switch (statusCode) {
    401  => _isLoginPath(path)
        ? const InvalidCredentialsFailure()
        : const UnauthorisedFailure(),
    403  => _isLoginPath(path)
        ? ForbiddenFailure(message)
        : const ForbiddenFailure(),
    null => const NetworkFailure(
        'Cannot reach the server. Check your internet connection and try again.',
      ),
    _    => ServerFailure(message, statusCode: statusCode),
  };
}

/// Extracts the human-readable error string from a backend error body.
/// Supports both envelope format { success, message } and plain { error }.
String _extractMessage(dynamic body) {
  if (body is Map<String, dynamic>) {
    return (body['message'] ?? body['error'] ?? 'Server error').toString();
  }
  return 'Server error';
}

bool _isLoginPath(String path) =>
    path == ApiConstants.login || path.endsWith(ApiConstants.login);
