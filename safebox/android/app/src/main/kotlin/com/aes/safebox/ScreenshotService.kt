package com.aes.safebox

import android.view.Window
import android.view.WindowManager.LayoutParams
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodChannel

class ScreenshotService {
    companion object {
        private const val CHANNEL = "sb_screenshot_security"
        private const val M_SET_SECURE_SCREEN = "sb_setSecureScreen"
        private const val M_GET_SECURE_SCREEN = "sb_getSecureScreen"
        private const val ARGUMENT = "sb_secure"

        @JvmStatic
        fun configure(binaryMessenger: BinaryMessenger, window: Window) {
            MethodChannel(binaryMessenger, CHANNEL).setMethodCallHandler { call, result ->
                when (call.method) {
                    M_SET_SECURE_SCREEN -> {
                        val secure = call.argument<Boolean>(ARGUMENT) ?: true
                            setSecureScreen(secure, window)
                            result.success(null)
                        }
                    M_GET_SECURE_SCREEN -> {
                        val isSecure = (window.attributes.flags and LayoutParams.FLAG_SECURE) != 0
                        result.success(isSecure)
                    }
                    else -> {
                        result.notImplemented()
                    }
                }
            }
        }

        @JvmStatic
        private fun setSecureScreen(secure: Boolean, window: Window) {
            if (secure) {
                window.setFlags(
                    LayoutParams.FLAG_SECURE,
                    LayoutParams.FLAG_SECURE
                )
            } else {
                window.clearFlags(LayoutParams.FLAG_SECURE)
            }
        }
    }
}