package com.aes.safebox

import android.os.Handler
import android.os.Looper
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class ShortcutChannelBridge(
  private val intentHandler: ShortcutIntentHandler
) {
  companion object {
    private const val CHANNEL = "com.aes.safebox/shortcuts"
  }

  private var channel: MethodChannel? = null
  private var dartReady = false
  private val handler = Handler(Looper.getMainLooper())

  fun setup(flutterEngine: FlutterEngine) {
    channel = MethodChannel(
      flutterEngine.dartExecutor.binaryMessenger,
      CHANNEL
    ).apply {
      setMethodCallHandler { call, result ->
        when (call.method) {
          "ready" -> {
            dartReady = true
            flushPending()
            result.success(null)
          }
          "getPendingShortcut" -> {
            result.success(intentHandler.consumePending())
          }
          "getPendingOtpAuth" -> {
            result.success(intentHandler.consumePendingOtpAuth())
          }
          else -> result.notImplemented()
        }
      }
    }
  }

  fun flushPending() {
    if (!dartReady) return
    val ch = channel ?: return
    intentHandler.pendingShortcut?.let { path ->
      handler.post { ch.invokeMethod("onShortcut", path) }
    }
    intentHandler.consumePendingOtpAuth()?.let { uri ->
      handler.post { ch.invokeMethod("onOtpAuthLink", uri) }
    }
  }

  fun destroy() {
    channel?.setMethodCallHandler(null)
    channel = null
    dartReady = false
  }
}
