import 'package:flutter/services.dart';

class ExamLockService {
  ExamLockService._();

  static const MethodChannel _channel =
      MethodChannel('nce.exam/lock_task');

  static Future<bool> startLockTask() async {
    try {
      final result = await _channel.invokeMethod<bool>('startLockTask');
      return result ?? false;
    } on PlatformException {
      return false;
    }
  }

  static Future<void> stopLockTask() async {
    try {
      await _channel.invokeMethod<void>('stopLockTask');
    } on PlatformException {
      // Best-effort unlock; ignore failures.
    }
  }
}
