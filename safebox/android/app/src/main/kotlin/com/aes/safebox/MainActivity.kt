package com.aes.safebox

import android.net.wifi.WifiManager
import io.flutter.embedding.android.FlutterFragmentActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterFragmentActivity() {
    private var multicastLock: WifiManager.MulticastLock? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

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
                        result.error(
                            "multicast_lock",
                            "acquire failed",
                            null
                        )
                    }
                }
                "release" -> {
                    try {
                        multicastLock?.let { if (it.isHeld) it.release() }
                        multicastLock = null
                        result.success(true)
                    } catch (_: Exception) {
                        result.error(
                            "multicast_lock",
                            "release failed",
                            null
                        )
                    }
                }
                else -> result.notImplemented()
            }
        }
    }

    override fun onDestroy() {
        multicastLock?.let { if (it.isHeld) it.release() }
        multicastLock = null
        super.onDestroy()
    }
}