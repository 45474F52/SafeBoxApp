package com.aes.safebox.biometric

import android.content.pm.PackageManager
import androidx.biometric.BiometricManager
import androidx.biometric.BiometricManager.Authenticators.BIOMETRIC_STRONG
import androidx.biometric.BiometricManager.Authenticators.BIOMETRIC_WEAK
import androidx.biometric.BiometricPrompt
import androidx.core.content.ContextCompat
import io.flutter.embedding.android.FlutterFragmentActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

/**
 * Нативная биометрия: BIOMETRIC_WEAK (strong + weak face), без device-credential
 * fallback. Коды ошибок маппятся в Dart в таксономию BiometricsException.
 * Секреты/пароли через канал не передаются.
 */
class BiometricBridge(private val activity: FlutterFragmentActivity) {

  companion object {
    private const val CHANNEL = "safebox/biometric"
  }

  private var channel: MethodChannel? = null
  private var pending: MethodChannel.Result? = null
  private var prompt: BiometricPrompt? = null

  fun attach(engine: FlutterEngine) {
    channel = MethodChannel(engine.dartExecutor.binaryMessenger, CHANNEL).apply {
      setMethodCallHandler { call, result ->
        when (call.method) {
          "getCapabilities" -> result.success(capabilities())
          "authenticate" -> authenticate(
            title = call.argument<String>("title") ?: "",
            subtitle = call.argument<String>("subtitle"),
            cancel = call.argument<String>("cancel") ?: "",
            result = result,
          )

          else -> result.notImplemented()
        }
      }
    }
  }

  fun detach() {
    runCatching { prompt?.cancelAuthentication() }
    prompt = null
    runCatching { pending?.error("cancelled", null, null) }
    pending = null
    channel?.setMethodCallHandler(null)
    channel = null
  }

  private fun capabilities(): Map<String, Any> {
    val bm = BiometricManager.from(activity)
    val weakOk = bm.canAuthenticate(BIOMETRIC_WEAK) == BiometricManager.BIOMETRIC_SUCCESS
    val strongOk = bm.canAuthenticate(BIOMETRIC_STRONG) == BiometricManager.BIOMETRIC_SUCCESS
    val pm = activity.packageManager
    val hasFace = pm.hasSystemFeature(PackageManager.FEATURE_FACE)
    val hasFingerprint = pm.hasSystemFeature(PackageManager.FEATURE_FINGERPRINT)
    val hasIris = pm.hasSystemFeature(PackageManager.FEATURE_IRIS)
    val enrolled = weakOk || strongOk
    val kinds = mutableListOf<String>()
    if (enrolled) {
      if (hasFace) kinds.add("face")
      if (hasFingerprint) kinds.add("fingerprint")
      if (hasIris) kinds.add("iris")
      if (strongOk) kinds.add("strong")
      if (weakOk) kinds.add("weak")
    }
    return mapOf(
      "supported" to (hasFace || hasFingerprint || hasIris),
      "canAuthenticate" to enrolled,
      "kinds" to kinds,
    )
  }

  private fun authenticate(
    title: String,
    subtitle: String?,
    cancel: String,
    result: MethodChannel.Result,
  ) {
    if (pending != null) {
      result.error("failed", null, null)
      return
    }
    val status = BiometricManager.from(activity).canAuthenticate(BIOMETRIC_WEAK)
    if (status != BiometricManager.BIOMETRIC_SUCCESS) {
      val code = when (status) {
        BiometricManager.BIOMETRIC_ERROR_NONE_ENROLLED,
        BiometricManager.BIOMETRIC_ERROR_NO_HARDWARE,
        BiometricManager.BIOMETRIC_ERROR_HW_UNAVAILABLE -> "unavailable"

        else -> "failed"
      }
      result.error(code, null, null)
      return
    }
    pending = result
    val callback = object : BiometricPrompt.AuthenticationCallback() {
      override fun onAuthenticationSucceeded(r: BiometricPrompt.AuthenticationResult) {
        finishSuccess()
      }

      override fun onAuthenticationError(errorCode: Int, errString: CharSequence) {
        finishError(mapError(errorCode))
      }
      // onAuthenticationFailed: неверный палец/лицо — промпт остаётся открытым.
    }
    val biometricPrompt = BiometricPrompt(
      activity,
      ContextCompat.getMainExecutor(activity),
      callback,
    )
    prompt = biometricPrompt
    val negative = cancel.ifEmpty { activity.getString(android.R.string.cancel) }
    val info = BiometricPrompt.PromptInfo.Builder()
      .setTitle(title.ifEmpty { activity.getString(android.R.string.unknownName) })
      .apply { if (!subtitle.isNullOrEmpty()) setSubtitle(subtitle) }
      .setNegativeButtonText(negative)
      .setAllowedAuthenticators(BIOMETRIC_WEAK)
      .setConfirmationRequired(false)
      .build()
    try {
      biometricPrompt.authenticate(info)
    } catch (_: Exception) {
      finishError("failed")
    }
  }

  private fun finishSuccess() {
    val r = pending ?: return
    pending = null
    prompt = null
    runCatching { r.success(true) }
  }

  private fun finishError(code: String) {
    val r = pending ?: return
    pending = null
    prompt = null
    runCatching { r.error(code, null, null) }
  }

  private fun mapError(code: Int): String = when (code) {
    BiometricPrompt.ERROR_USER_CANCELED,
    BiometricPrompt.ERROR_NEGATIVE_BUTTON,
    BiometricPrompt.ERROR_CANCELED,
    BiometricPrompt.ERROR_TIMEOUT -> "cancelled"

    BiometricPrompt.ERROR_NO_BIOMETRICS,
    BiometricPrompt.ERROR_HW_NOT_PRESENT,
    BiometricPrompt.ERROR_HW_UNAVAILABLE -> "unavailable"

    BiometricPrompt.ERROR_LOCKOUT,
    BiometricPrompt.ERROR_LOCKOUT_PERMANENT -> "locked"

    else -> "failed"
  }
}
