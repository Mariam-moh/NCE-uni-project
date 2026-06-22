package com.example.nce_app

import android.app.ActivityManager
import android.content.Context
import android.os.Build
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.embedding.android.FlutterActivity
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private val lockTaskChannel = "nce.exam/lock_task"

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, lockTaskChannel)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "startLockTask" -> {
                        result.success(startExamLockTaskMode())
                    }

                    "stopLockTask" -> {
                        stopExamLockTaskMode()
                        result.success(null)
                    }

                    else -> result.notImplemented()
                }
            }
    }

    private fun startExamLockTaskMode(): Boolean {
        return try {
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.LOLLIPOP) {
                startLockTask()
                true
            } else {
                false
            }
        } catch (_: IllegalArgumentException) {
            false
        } catch (_: SecurityException) {
            false
        } catch (_: IllegalStateException) {
            false
        }
    }

    private fun stopExamLockTaskMode() {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.LOLLIPOP) return

        val activityManager = getSystemService(Context.ACTIVITY_SERVICE) as? ActivityManager
        val lockState = activityManager?.lockTaskModeState
        if (lockState != ActivityManager.LOCK_TASK_MODE_NONE) {
            try {
                stopLockTask()
            } catch (_: IllegalArgumentException) {
            } catch (_: SecurityException) {
            } catch (_: IllegalStateException) {
            }
        }
    }
}
