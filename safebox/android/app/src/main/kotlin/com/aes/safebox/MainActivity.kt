package com.aes.safebox

import android.Manifest
import android.app.NotificationChannel
import android.app.NotificationManager
import android.content.Intent
import android.content.pm.PackageManager
import android.os.Build
import android.os.Bundle
import androidx.core.app.ActivityCompat
import androidx.core.content.ContextCompat
import com.aes.safebox.autofill.AutofillBridge
import io.flutter.embedding.android.FlutterFragmentActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterFragmentActivity() {
  private lateinit var multicastManager: MulticastLockManager
  private lateinit var intentHandler: ShortcutIntentHandler
  private lateinit var shortcutBridge: ShortcutChannelBridge
  private lateinit var usbKeyBridge: UsbKeyBridge

  override fun onCreate(savedInstanceState: Bundle?) {
    super.onCreate(savedInstanceState)
    ensureReceiverChannel()
    AutofillBridge.ensure(this)
    requestNotificationPermission()
    multicastManager = MulticastLockManager(applicationContext)
    intentHandler = ShortcutIntentHandler()
    shortcutBridge = ShortcutChannelBridge(intentHandler)
    usbKeyBridge = UsbKeyBridge(this)
    intentHandler.handleIntent(intent)
  }

  private fun ensureReceiverChannel() {
    val manager = getSystemService(NOTIFICATION_SERVICE)
      as? NotificationManager ?: return
    val channelId = "safebox_receiver"
    if (manager.getNotificationChannel(channelId) != null) return
    val channel = NotificationChannel(
      channelId,
      getString(R.string.receiverChannelName),
      NotificationManager.IMPORTANCE_LOW,
    ).apply {
      description = getString(R.string.receiverText)
      setShowBadge(false)
      setSound(null, null)
      enableVibration(false)
    }
    manager.createNotificationChannel(channel)
  }

  private fun requestNotificationPermission() {
    if (Build.VERSION.SDK_INT < Build.VERSION_CODES.TIRAMISU) return
    val granted = ContextCompat.checkSelfPermission(
      this,
      Manifest.permission.POST_NOTIFICATIONS,
    ) == PackageManager.PERMISSION_GRANTED
    if (granted) return
    ActivityCompat.requestPermissions(
      this,
      arrayOf(Manifest.permission.POST_NOTIFICATIONS),
      1001,
    )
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
    shortcutBridge.setup(flutterEngine)
    shortcutBridge.flushPending()
    AutofillBridge.attach(flutterEngine) {}
    usbKeyBridge.attach(flutterEngine)
  }

  private fun setupMulticastChannel(flutterEngine: FlutterEngine) {
    MethodChannel(
      flutterEngine.dartExecutor.binaryMessenger,
      "safebox/sync_multicast"
    ).setMethodCallHandler { call, result ->
      when (call.method) {
        "acquire" -> {
          if (multicastManager.acquire()) result.success(true)
          else result.error("multicast_lock", "acquire failed", null)
        }
        "release" -> {
          if (multicastManager.release()) result.success(true)
          else result.error("multicast_lock", "release failed", null)
        }
        else -> result.notImplemented()
      }
    }
  }

  override fun onDestroy() {
    AutofillBridge.detach()
    shortcutBridge.destroy()
    usbKeyBridge.detach()
    intentHandler.reset()
    multicastManager.destroy()
    super.onDestroy()
  }
}
