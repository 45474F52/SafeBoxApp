package com.aes.safebox

import android.content.Intent
import android.os.Bundle
import android.provider.Settings
import android.view.WindowManager
import com.aes.safebox.accessibility.AccessibilityPrefs
import com.aes.safebox.autofill.AutofillBridge
import com.aes.safebox.biometric.BiometricBridge
import com.aes.safebox.clipboard.SafeBoxClipboardGuard
import com.aes.safebox.privacy.PrivacyCoverManager
import io.flutter.embedding.android.FlutterFragmentActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import androidx.core.net.toUri
import com.aes.safebox.clipboard.ClipboardChannelBridge

class MainActivity : FlutterFragmentActivity() {

  private lateinit var multicastManager: MulticastLockManager
  private lateinit var intentHandler: ShortcutIntentHandler
  private lateinit var shortcutBridge: ShortcutChannelBridge
  private lateinit var usbKeyBridge: UsbKeyBridge
  private lateinit var clipboardBridge: ClipboardChannelBridge
  private lateinit var biometricBridge: BiometricBridge
  private lateinit var privacyCover: PrivacyCoverManager

  override fun onCreate(savedInstanceState: Bundle?) {
    super.onCreate(savedInstanceState)
    AutofillBridge.ensure(this)
    multicastManager = MulticastLockManager(applicationContext)
    intentHandler = ShortcutIntentHandler()
    shortcutBridge = ShortcutChannelBridge(intentHandler)
    usbKeyBridge = UsbKeyBridge(this)
    biometricBridge = BiometricBridge(this)
    privacyCover = PrivacyCoverManager(this)
    privacyCover.applyRecentsProtection()
    SafeBoxClipboardGuard.attach(this)
    clipboardBridge = ClipboardChannelBridge()
    intentHandler.handleIntent(intent)
  }

  override fun onNewIntent(intent: Intent) {
    super.onNewIntent(intent)
    setIntent(intent)
    intentHandler.handleIntent(intent)
    shortcutBridge.flushPending()
  }

  override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
    super.configureFlutterEngine(flutterEngine)
    setupMulticastChannel(flutterEngine)
    setupSystemSettingsChannel(flutterEngine)
    setupScreenshotProtectionChannel(flutterEngine)
    shortcutBridge.setup(flutterEngine)
    shortcutBridge.flushPending()
    AutofillBridge.attach(flutterEngine) {}
    usbKeyBridge.attach(flutterEngine)
    clipboardBridge.setup(flutterEngine)
    biometricBridge.attach(flutterEngine)
    privacyCover.attach(flutterEngine)
  }

  override fun onPause() {
    // Заглушка ДО super.onPause: PrivacyCoverManager сам проверяет
    // FLAG_SECURE и не показывается при включённой защите.
    privacyCover.onPaused()
    super.onPause()
  }

  override fun onResume() {
    super.onResume()
    privacyCover.onResumed()
  }

  /// Немедленное применение защиты скриншотов (FLAG_SECURE).
  /// PrivacyCoverManager читает флаг окна динамически — конфликтов нет;
  /// при включении защиты прячем уже показанный cover.
  private fun setupScreenshotProtectionChannel(flutterEngine: FlutterEngine) {
    MethodChannel(
      flutterEngine.dartExecutor.binaryMessenger,
      "safebox/screenshot_protection",
    ).setMethodCallHandler { call, result ->
      when (call.method) {
        "setEnabled" -> {
          val enabled = call.argument<Boolean>("enabled") ?: true
          if (enabled) {
            window.addFlags(WindowManager.LayoutParams.FLAG_SECURE)
            privacyCover.hide()
          } else {
            window.clearFlags(WindowManager.LayoutParams.FLAG_SECURE)
          }
          result.success("applied")
        }
        else -> result.notImplemented()
      }
    }
  }

  private fun setupMulticastChannel(flutterEngine: FlutterEngine) {
    MethodChannel(
      flutterEngine.dartExecutor.binaryMessenger,
      "safebox/sync_multicast",
    ).setMethodCallHandler { call, result ->
      when (call.method) {
        "acquire" -> {
          if (multicastManager.acquire()) result.success(true)
          else result.error(
            "multicast_lock",
            "acquire failed",
            null
          )
        }
        "release" -> {
          if (multicastManager.release()) result.success(true)
          else result.error(
            "multicast_lock",
            "release failed",
            null
          )
        }
        else -> result.notImplemented()
      }
    }
  }

  private fun setupSystemSettingsChannel(flutterEngine: FlutterEngine) {
    MethodChannel(
      flutterEngine.dartExecutor.binaryMessenger,
      "safebox/system_settings",
    ).setMethodCallHandler { call, result ->
      when (call.method) {
        "openNotificationSettings" -> {
          openAppNotificationSettings(); result.success(true)
        }
        "isAccessibilityServiceEnabled" -> {
          result.success(AccessibilityPrefs.isServiceEnabled(this))
        }
        "openAccessibilitySettings" -> {
          openAccessibilitySettings(); result.success(true)
        }
        "getAccessibilityAutofillEnabled" -> {
          result.success(AccessibilityPrefs.isEnabled(this))
        }
        "setAccessibilityAutofillEnabled" -> {
          val enabled = call.argument<Boolean>("enabled") ?: false
          AccessibilityPrefs.setEnabled(this, enabled)
          result.success(true)
        }
        else -> result.notImplemented()
      }
    }
  }

  private fun openAppNotificationSettings() {
    val intent = Intent(Settings.ACTION_APP_NOTIFICATION_SETTINGS)
      .putExtra(Settings.EXTRA_APP_PACKAGE, packageName)
      .addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
    try {
      startActivity(intent)
    } catch (_: Exception) {
      startActivity(appDetailsIntent().addFlags(Intent.FLAG_ACTIVITY_NEW_TASK))
    }
  }

  private fun openAccessibilitySettings() {
    val intent = Intent(Settings.ACTION_ACCESSIBILITY_SETTINGS)
      .addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
    try {
      startActivity(intent)
    } catch (_: Exception) {
      startActivity(appDetailsIntent().addFlags(Intent.FLAG_ACTIVITY_NEW_TASK))
    }
  }

  private fun appDetailsIntent(): Intent =
    Intent(Settings.ACTION_APPLICATION_DETAILS_SETTINGS)
      .setData("package:$packageName".toUri())

  override fun onDestroy() {
    AutofillBridge.detach()
    shortcutBridge.destroy()
    usbKeyBridge.detach()
    clipboardBridge.destroy()
    biometricBridge.detach()
    privacyCover.detach()
    SafeBoxClipboardGuard.detach()
    intentHandler.reset()
    multicastManager.destroy()
    super.onDestroy()
  }
}
