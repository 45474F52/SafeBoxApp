package com.aes.safebox

import android.content.Intent

class ShortcutIntentHandler {

  companion object {
    private const val SCHEME = "safebox"
    private const val OTPAUTH_SCHEME = "otpauth"
    private const val MAX_OTPAUTH_LENGTH = 4096
    private val ALLOWED_PATHS = setOf("scan-qr", "new-password", "sync", "otp")
    private val OTPAUTH_HOSTS = setOf("totp", "hotp")
  }

  var pendingShortcut: String? = null
    private set

  var pendingOtpAuth: String? = null
    private set

  fun handleIntent(intent: Intent?): String? {
    if (intent == null || intent.action != Intent.ACTION_VIEW) return null
    val uri = intent.data ?: return null
    if (uri.scheme.equals(OTPAUTH_SCHEME, ignoreCase = true)) {
      val host = uri.host?.lowercase()
      val raw = uri.toString()
      if (host in OTPAUTH_HOSTS && raw.length <= MAX_OTPAUTH_LENGTH) {
        pendingOtpAuth = raw
      }

      consumeIntent(intent)
      return null
    }

    val path = extractShortcut(intent) ?: return null
    pendingShortcut = path
    consumeIntent(intent)
    return path
  }

  private fun extractShortcut(intent: Intent?): String? {
    if (intent == null || intent.action != Intent.ACTION_VIEW) return null
    val uri = intent.data ?: return null
    if (uri.scheme != SCHEME) return null
    val path = uri.host ?: uri.path?.trimStart('/') ?: return null
    return if (path in ALLOWED_PATHS) path else null
  }

  private fun consumeIntent(intent: Intent) {
    intent.data = null
    intent.action = Intent.ACTION_MAIN
  }

  fun consumePending(): String? {
    val path = pendingShortcut
    pendingShortcut = null
    return path
  }

  fun consumePendingOtpAuth(): String? {
    val uri = pendingOtpAuth
    pendingOtpAuth = null
    return uri
  }

  fun reset() {
    pendingShortcut = null
    pendingOtpAuth = null
  }
}
