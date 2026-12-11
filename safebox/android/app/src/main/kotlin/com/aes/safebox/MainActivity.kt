package com.aes.safebox

import android.content.Intent
import android.net.wifi.WifiManager
import android.os.Bundle
import io.flutter.embedding.android.FlutterFragmentActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterFragmentActivity() {

    private companion object {
        const val SHORTCUT_CHANNEL = "com.aes.safebox/shortcuts"
        const val SCHEME = "safebox"
        val ALLOWED_PATHS = setOf("new-password", "scan-qr", "sync")
    }

    private var multicastLock: WifiManager.MulticastLock? = null

    private var shortcutChannel: MethodChannel? = null
    private var pendingShortcut: String? = null
    private var dartReady = false

    override fun onCreate(savedInstanceState: Bundle?) {
        // super.onCreate поднимает engine и вызывает configureFlutterEngine
        super.onCreate(savedInstanceState)
        handleShortcutIntent(intent)
    }

    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        setIntent(intent)
        handleShortcutIntent(intent)
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        setupMulticastChannel(flutterEngine)
        setupShortcutChannel(flutterEngine)
    }

    // ---------- App Shortcuts ----------

    private fun setupShortcutChannel(flutterEngine: FlutterEngine) {
        shortcutChannel = MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            SHORTCUT_CHANNEL
        ).apply {
            setMethodCallHandler { call, result ->
                when (call.method) {
                    // Dart зарегистрировал handler — можно пушить
                    "ready" -> {
                        dartReady = true
                        flushShortcut()
                        result.success(null)
                    }
                    // Cold start: Flutter забирает путь сам (consume)
                    "getPendingShortcut" -> {
                        val path = pendingShortcut
                        pendingShortcut = null
                        result.success(path)
                    }
                    else -> result.notImplemented()
                }
            }
        }
    }

    private fun handleShortcutIntent(intent: Intent?) {
        val path = extractShortcut(intent) ?: return
        pendingShortcut = path
        // гасим data/action, чтобы recreate или restore процесса не повторил действие
        intent?.let {
            it.data = null
            it.action = Intent.ACTION_MAIN
        }
        flushShortcut()
    }

    private fun extractShortcut(intent: Intent?): String? {
        if (intent == null || intent.action != Intent.ACTION_VIEW) return null
        val uri = intent.data ?: return null
        if (uri.scheme != SCHEME) return null
        val path = uri.host ?: uri.path?.trimStart('/') ?: return null
        // whitelist: safebox:// доступен из браузера (BROWSABLE)
        return if (path in ALLOWED_PATHS) path else null
    }

    private fun flushShortcut() {
        if (!dartReady) return
        val channel = shortcutChannel ?: return
        val path = pendingShortcut ?: return
        pendingShortcut = null // ровно одна доставка: либо push, либо pull
        runOnUiThread { channel.invokeMethod("onShortcut", path) }
    }

    // ---------- Sync multicast ----------

    private fun setupMulticastChannel(flutterEngine: FlutterEngine) {
        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            "safebox/sync_multicast"
        ).setMethodCallHandler { call, result ->
            when (call.method) {
                "acquire" -> {
                    try {
                        if (multicastLock == null) {
                            val wifi = applicationContext
                                .getSystemService(WIFI_SERVICE) as? WifiManager
                                ?: return@setMethodCallHandler result.error(
                                    "multicast_lock",
                                    "no_wifi_service",
                                    null
                                )
                            multicastLock = wifi.createMulticastLock("safebox-sync").apply {
                                setReferenceCounted(false)
                            }
                        }
                        multicastLock!!.acquire()
                        result.success(true)
                    } catch (_: Exception) {
                        result.error("multicast_lock", "acquire failed", null)
                    }
                }
                "release" -> {
                    try {
                        multicastLock?.let { if (it.isHeld) it.release() }
                        multicastLock = null
                        result.success(true)
                    } catch (_: Exception) {
                        result.error("multicast_lock", "release failed", null)
                    }
                }
                else -> result.notImplemented()
            }
        }
    }

    override fun onDestroy() {
        shortcutChannel?.setMethodCallHandler(null)
        shortcutChannel = null
        dartReady = false
        pendingShortcut = null
        multicastLock?.let { if (it.isHeld) it.release() }
        multicastLock = null
        super.onDestroy()
    }
}