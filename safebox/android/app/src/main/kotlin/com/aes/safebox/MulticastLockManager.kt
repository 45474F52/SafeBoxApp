package com.aes.safebox

import android.content.Context
import android.net.wifi.WifiManager

class MulticastLockManager(private val context: Context) {
    private var multicastLock: WifiManager.MulticastLock? = null

    fun acquire(): Boolean {
        return try {
            if (multicastLock == null) {
                val wifi = context.getSystemService(Context.WIFI_SERVICE) as? WifiManager
                    ?: return false
                multicastLock = wifi.createMulticastLock("safebox-sync").apply {
                    setReferenceCounted(false)
                }
            }
            multicastLock!!.acquire()
            true
        } catch (_: Exception) {
            false
        }
    }

    fun release(): Boolean {
        return try {
            multicastLock?.let { if (it.isHeld) it.release() }
            multicastLock = null
            true
        } catch (_: Exception) {
            false
        }
    }

    fun destroy() {
        release()
    }
}