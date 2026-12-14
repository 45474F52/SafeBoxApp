package com.aes.safebox

import android.content.Intent
import android.os.Bundle
import com.aes.safebox.autofill.AutofillBridge
import io.flutter.embedding.android.FlutterFragmentActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterFragmentActivity() {
    private lateinit var multicastManager: MulticastLockManager
    private lateinit var intentHandler: ShortcutIntentHandler
    private lateinit var shortcutBridge: ShortcutChannelBridge

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        multicastManager = MulticastLockManager(applicationContext)
        intentHandler = ShortcutIntentHandler()
        shortcutBridge = ShortcutChannelBridge(intentHandler)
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
        shortcutBridge.setup(flutterEngine)
        shortcutBridge.flushPending()
        AutofillBridge.attach(flutterEngine) {}
    }

    private fun setupMulticastChannel(flutterEngine: FlutterEngine) {
        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            "safebox/sync_multicast"
        ).setMethodCallHandler { call, result ->
            when (call.method) {
                "acquire" -> {
                    if (multicastManager.acquire()) {
                        result.success(true)
                    } else {
                        result.error("multicast_lock", "acquire failed", null)
                    }
                }
                "release" -> {
                    if (multicastManager.release()) {
                        result.success(true)
                    } else {
                        result.error("multicast_lock", "release failed", null)
                    }
                }
                else -> result.notImplemented()
            }
        }
    }

    override fun onDestroy() {
        shortcutBridge.destroy()
        intentHandler.reset()
        multicastManager.destroy()
        super.onDestroy()
    }
}