package com.aes.safebox.clipboard

import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

/** Dart → Kotlin bridge для safebox/clipboard MethodChannel. */
class ClipboardChannelBridge {
  private var channel: MethodChannel? = null

  fun setup(engine: FlutterEngine) {
    channel = MethodChannel(engine.dartExecutor.binaryMessenger, CHANNEL).apply {
      setMethodCallHandler { call, result ->
        when (call.method) {
          "copySensitive" -> {
            val text = call.argument<String>("text")
            val ttlMs = call.argument<Int>("ttlMs")?.toLong()
            if (text == null) {
              result.error("INVALID_ARG", "text is null", null)
              return@setMethodCallHandler
            }
            SafeBoxClipboardGuard.copySensitive(text, ttlMs)
            result.success(true)
          }
          "applyConfig" -> {
            val enabled = call.argument<Boolean>("enabled") ?: false
            val ttlMs = call.argument<Int>("ttlMs")?.toLong() ?: 30_000L
            val mode = call.argument<String>("mode") ?: "safe"
            SafeBoxClipboardGuard.applyConfig(
              enabled = enabled,
              ttlMs = ttlMs,
              aggressive = mode == "aggressive",
            )
            result.success(true)
          }
          "cancelPendingClear" -> {
            SafeBoxClipboardGuard.cancelPendingClear()
            result.success(true)
          }
          else -> result.notImplemented()
        }
      }
    }
  }

  fun destroy() {
    channel?.setMethodCallHandler(null)
    channel = null
  }

  companion object {
    private const val CHANNEL = "safebox/clipboard"
  }
}
