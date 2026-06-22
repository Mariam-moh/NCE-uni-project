// lib/core/services/camera_service.dart
//
// Captures frames periodically during an exam and sends raw bytes to
// POST /exam/analyze/:sessionId for AI face analysis.

import 'dart:async';
import 'dart:io';

import 'package:camera/camera.dart';
import 'package:flutter/services.dart';
import 'package:permission_handler/permission_handler.dart';

enum CameraInitState {
  idle,
  initializing,
  ready,
  permissionDenied,
  noCamera,
  failed,
}

class CameraService {
  CameraService._();
  static final CameraService instance = CameraService._();

  CameraController? _controller;
  List<CameraDescription> _cameras = [];
  bool _initialized = false;
  CameraInitState _state = CameraInitState.idle;
  String? _errorMessage;

  /// Ask for camera permission at most once per app session.
  bool _permissionRequested = false;
  bool _permissionGranted = false;

  CameraController? get controller => _controller;
  bool get isInitialized => _initialized;
  CameraInitState get state => _state;
  String? get errorMessage => _errorMessage;

  static const Duration captureInterval = Duration(seconds: 3);

  Timer? _captureTimer;
  int? _monitoringSessionId;
  void Function(int sessionId, Uint8List frameBytes)? _onFrameCaptured;
  bool _isCapturing = false;

  bool get isMonitoring => _captureTimer != null;

  Future<bool> _ensurePermission() async {
    if (_permissionGranted) return true;

    var status = await Permission.camera.status;
    if (status.isGranted) {
      _permissionGranted = true;
      return true;
    }

    // Never call request() more than once — repeated calls re-open the
    // Android emulator "Turn on Camera" overlay during the exam.
    if (_permissionRequested) {
      _state = CameraInitState.permissionDenied;
      _errorMessage = 'Camera permission was denied.';
      return false;
    }

    _permissionRequested = true;
    status = await Permission.camera.request();
    _permissionGranted = status.isGranted;

    if (!_permissionGranted) {
      _state = CameraInitState.permissionDenied;
      _errorMessage = status.isPermanentlyDenied
          ? 'Camera permission is permanently denied. Enable it from settings.'
          : 'Camera permission was denied.';
    }

    return _permissionGranted;
  }

  Future<bool> init() async {
    if (_initialized && _controller != null) {
      return true;
    }

    _state = CameraInitState.initializing;
    _errorMessage = null;

    try {
      if (!await _ensurePermission()) {
        _initialized = false;
        return false;
      }

      _cameras = await availableCameras();
      if (_cameras.isEmpty) {
        _initialized = false;
        _state = CameraInitState.noCamera;
        _errorMessage = 'No camera found.';
        return false;
      }

      final front = _cameras.firstWhere(
        (c) => c.lensDirection == CameraLensDirection.front,
        orElse: () => _cameras.first,
      );

      await _controller?.dispose();
      _controller = CameraController(
        front,
        ResolutionPreset.medium,
        enableAudio: false,
      );

      await _controller!.initialize();
      await _controller!.lockCaptureOrientation(DeviceOrientation.portraitUp);

      _initialized = true;
      _state = CameraInitState.ready;
      return true;
    } on CameraException catch (e) {
      _initialized = false;
      _state = CameraInitState.failed;
      _errorMessage = e.description ?? e.code;
      return false;
    } catch (_) {
      _initialized = false;
      _state = CameraInitState.failed;
      _errorMessage = 'Unexpected error.';
      return false;
    }
  }

  void startMonitoring({
    required int sessionId,
    required void Function(int sessionId, Uint8List frameBytes) onFrameCaptured,
  }) {
    if (!_initialized || _controller == null) return;
    if (_captureTimer != null) return;

    _monitoringSessionId = sessionId;
    _onFrameCaptured = onFrameCaptured;

    // Wait for the preview surface before the first still capture so the
    // emulator does not pop the virtual-camera permission overlay mid-exam.
    Future<void>.delayed(captureInterval, () {
      if (_monitoringSessionId == null || _onFrameCaptured == null) return;
      _captureAndNotify();
      _captureTimer =
          Timer.periodic(captureInterval, (_) => _captureAndNotify());
    });
  }

  void stopMonitoring() {
    _captureTimer?.cancel();
    _captureTimer = null;
    _monitoringSessionId = null;
    _onFrameCaptured = null;
  }

  Future<void> dispose() async {
    stopMonitoring();
    await _controller?.dispose();
    _controller = null;
    _initialized = false;
    _state = CameraInitState.idle;
    _errorMessage = null;
  }

  Future<void> _captureAndNotify() async {
    if (_isCapturing) return;
    if (_controller == null || !(_controller!.value.isInitialized)) return;
    if (_monitoringSessionId == null || _onFrameCaptured == null) return;

    _isCapturing = true;
    XFile? file;
    try {
      file = await _controller!.takePicture();
      final bytes = await File(file.path).readAsBytes();
      _onFrameCaptured!(_monitoringSessionId!, bytes);
    } catch (_) {
      // Camera error — skip this frame silently
    } finally {
      if (file != null) {
        try {
          await File(file.path).delete();
        } catch (_) {}
      }
      _isCapturing = false;
    }
  }
}
