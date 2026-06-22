// lib/core/services/violation_ws_service.dart
//
// ── Backend Socket.IO contract ───────────────────────────────────────────────
//
//   CONNECT:  Socket.IO to base URL
//             auth: { token: <JWT>, sessionId: <number> }
//
//   SERVER → CLIENT events:
//
//   "violation"  payload: { violationType, warningCount, message }
//       Incremental real-time violation event.
//
//   "session_terminated"  payload: { code: "MAX_INTEGRITY_WARNINGS", message }
//       Session has been forcibly ended by the server.
//
// ─────────────────────────────────────────────────────────────────────────────

import 'dart:async';

import 'package:socket_io_client/socket_io_client.dart' as sio;

import '../constants/api_constants.dart';
import '../storage/token_storage.dart';

/// Connection state of the Socket.IO connection.
enum WsState { disconnected, connecting, connected, error }

/// Payload for a live violation event from the server.
///
/// Socket.IO "violation" payload:
///   { sessionId, violationType, warningCount, message }
class LiveViolationEvent {
  final int    sessionId;
  final String violationType;
  final int    warningCount;
  final String message;

  const LiveViolationEvent({
    required this.sessionId,
    required this.violationType,
    required this.warningCount,
    required this.message,
  });

  factory LiveViolationEvent.fromMap(Map<dynamic, dynamic> map) =>
      LiveViolationEvent(
        sessionId:     (map['sessionId'] as num?)?.toInt() ?? 0,
        violationType: map['violationType']?.toString() ?? '',
        warningCount:  (map['warningCount'] as num?)?.toInt() ?? 0,
        message:       map['message']?.toString() ?? '',
      );
}

/// Payload for a session_terminated event from the server.
class SessionTerminatedEvent {
  final String code;
  final String message;

  const SessionTerminatedEvent({required this.code, required this.message});

  factory SessionTerminatedEvent.fromMap(Map<dynamic, dynamic> map) =>
      SessionTerminatedEvent(
        code: map['code']?.toString() ?? 'MAX_INTEGRITY_WARNINGS',
        message: map['message']?.toString() ?? '',
      );
}

// ─────────────────────────────────────────────────────────────────────────────
// ViolationSocketService
//
// Singleton managing the Socket.IO connection for real-time proctoring events.
//
// Usage (student exam screen):
//   await ViolationSocketService.instance.connect(
//     tokenStorage: tokenStorage,
//     sessionId: session.id,
//   );
//   service.violationStream.listen((e) { /* update warning count */ });
//   service.terminatedStream.listen((e) { /* end exam */ });
//   await service.disconnect();
//
// Usage (monitor dashboard):
//   Connect without sessionId (omit it) to receive cross-session events
//   if the backend supports it; otherwise connect per-session.
// ─────────────────────────────────────────────────────────────────────────────
class ViolationSocketService {
  ViolationSocketService._();
  static final ViolationSocketService instance = ViolationSocketService._();

  sio.Socket? _socket;
  bool _userDisconnected = false;

  // ── State stream ───────────────────────────────────────────────────────────
  final _stateController = StreamController<WsState>.broadcast();
  Stream<WsState> get stateStream => _stateController.stream;
  WsState _state = WsState.disconnected;
  WsState get currentState => _state;

  void _setState(WsState s) {
    _state = s;
    if (!_stateController.isClosed) _stateController.add(s);
  }

  // ── Event streams ──────────────────────────────────────────────────────────
  final _violationController =
      StreamController<LiveViolationEvent>.broadcast();
  Stream<LiveViolationEvent> get violationStream =>
      _violationController.stream;

  final _terminatedController =
      StreamController<SessionTerminatedEvent>.broadcast();
  Stream<SessionTerminatedEvent> get terminatedStream =>
      _terminatedController.stream;

  // ── Public API ─────────────────────────────────────────────────────────────

  /// Open the Socket.IO connection.
  /// [sessionId] is required per the API auth contract.
  Future<void> connect({
    required TokenStorage tokenStorage,
    required int sessionId,
  }) async {
    if (_state == WsState.connected || _state == WsState.connecting) return;

    _userDisconnected = false;
    _setState(WsState.connecting);

    final token = await tokenStorage.getAccessToken() ?? '';

    _socket = sio.io(
      ApiConstants.baseUrl,
      sio.OptionBuilder()
          .setTransports(['websocket'])
          .disableAutoConnect()
          .setAuth({'token': token, 'sessionId': sessionId})
          .build(),
    );

    _socket!
      ..onConnect((_) {
        _setState(WsState.connected);
      })
      ..onDisconnect((_) {
        if (!_userDisconnected) _setState(WsState.disconnected);
      })
      ..onConnectError((_) {
        _setState(WsState.error);
      })
      ..on('violation', (data) {
        if (!_violationController.isClosed && data is Map) {
          _violationController.add(LiveViolationEvent.fromMap(data));
        }
      })
      ..on('session_terminated', (data) {
        if (!_terminatedController.isClosed && data is Map) {
          _terminatedController.add(SessionTerminatedEvent.fromMap(data));
        }
      });

    _socket!.connect();
  }

  /// Cleanly close the connection.
  Future<void> disconnect() async {
    _userDisconnected = true;
    _socket?.disconnect();
    _socket?.dispose();
    _socket = null;
    _setState(WsState.disconnected);
  }

  /// Dispose all resources — call from the last widget's dispose().
  void dispose() {
    _userDisconnected = true;
    _socket?.dispose();
    _socket = null;
    _stateController.close();
    _violationController.close();
    _terminatedController.close();
  }
}
