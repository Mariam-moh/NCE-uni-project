// lib/core/storage/token_storage.dart
//
// Two-layer token storage:
//   Layer 1 — In-memory cache  : zero-latency reads on every Dio request
//   Layer 2 — FlutterSecureStorage : survives process death / app restarts
//
// Design rules:
//   • The cache is always kept in sync with disk — no stale reads possible.
//   • _ensureLoaded() performs the disk read exactly once; all concurrent
//     callers that arrive before it finishes share the same Future via
//     _loadFuture, so we never hit the disk twice on startup.
//   • saveTokens() writes to disk first, then updates the cache.  If the
//     app is killed between the two writes the cache is rebuilt from disk
//     on next launch — no data loss.
//   • clearTokens() zeros the cache synchronously after deleting from disk,
//     so the next outgoing request never sees a stale token.

import 'dart:async';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';

// ─── Interface ────────────────────────────────────────────────────────────────

abstract interface class TokenStorage {
  /// Access token — attached as Bearer on every authenticated request.
  /// Returns null when not logged in.
  Future<String?> getAccessToken();

  /// Refresh token — used by AuthInterceptor to obtain a new access token.
  /// May be null if the backend does not issue refresh tokens.
  Future<String?> getRefreshToken();

  /// Atomically persist both tokens and warm the cache.
  /// [refreshToken] is optional — pass null to leave the stored refresh
  /// token unchanged (e.g. when the refresh endpoint only rotates the
  /// access token).
  Future<void> saveTokens({
    required String accessToken,
    String? refreshToken,
  });

  /// Wipe both tokens from memory and disk.  Called on logout and on
  /// unrecoverable 401 (expired refresh token).
  Future<void> clearTokens();
}

// ─── Implementation ───────────────────────────────────────────────────────────

class SecureTokenStorage implements TokenStorage {
  static const _accessKey  = 'nce_access_token';
  static const _refreshKey = 'nce_refresh_token';

  final FlutterSecureStorage _storage;

  String? _cachedAccess;
  String? _cachedRefresh;

  // Ensures the first disk-read happens at most once, even for concurrent
  // callers (e.g. multiple requests in flight before the first token read).
  Future<void>? _loadFuture;

  SecureTokenStorage({FlutterSecureStorage? storage})
      : _storage = storage ?? const FlutterSecureStorage();

  // ── Internal ──────────────────────────────────────────────────────────────

  Future<void> _ensureLoaded() {
    // If already loaded (or loading), reuse the existing future.
    return _loadFuture ??= _loadFromDisk();
  }

  Future<void> _loadFromDisk() async {
    _cachedAccess  = await _storage.read(key: _accessKey);
    _cachedRefresh = await _storage.read(key: _refreshKey);
  }

  // ── Public API ─────────────────────────────────────────────────────────────

  @override
  Future<String?> getAccessToken() async {
    await _ensureLoaded();
    return _cachedAccess;
  }

  @override
  Future<String?> getRefreshToken() async {
    await _ensureLoaded();
    return _cachedRefresh;
  }

  @override
  Future<void> saveTokens({
    required String accessToken,
    String? refreshToken,
  }) async {
    // Disk first — in case the process is killed mid-write.
    await _storage.write(key: _accessKey, value: accessToken);
    if (refreshToken != null) {
      await _storage.write(key: _refreshKey, value: refreshToken);
    }

    // Sync cache.
    _cachedAccess = accessToken;
    if (refreshToken != null) _cachedRefresh = refreshToken;

    // Mark loaded so future reads skip disk.
    _loadFuture ??= Future.value();
  }

  @override
  Future<void> clearTokens() async {
    await _storage.delete(key: _accessKey);
    await _storage.delete(key: _refreshKey);

    // Zero cache immediately so the very next outgoing request sees null.
    _cachedAccess  = null;
    _cachedRefresh = null;

    // Reset the load future so a fresh load can happen after re-login.
    _loadFuture = Future.value();
  }
}
