package com.aes.safebox

import android.app.Activity
import android.os.Bundle
import android.util.Log
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class AutofillAuthActivity : Activity() {

    companion object {
        private const val TAG = "AutofillAuth"
        private const val CHANNEL = "com.safebox.autofill/methods"
    }

    private var methodChannel: MethodChannel? = null
    private var flutterEngine: FlutterEngine? = null

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        Log.d(TAG, "AutofillAuthActivity created")
        initMethodChannel()
        requestBiometricUnlock()
    }

    private fun initMethodChannel() {
        flutterEngine = FlutterEngine(this)
        methodChannel = MethodChannel(
            flutterEngine!!.dartExecutor.binaryMessenger,
            CHANNEL
        )
    }

    private fun requestBiometricUnlock() {
        methodChannel?.invokeMethod(
            "autofill.request_biometric_unlock",
            null,
            object : MethodChannel.Result {
                override fun success(result: Any?) {
                    val unlocked = result as? Boolean ?: false
                    Log.d(TAG, "Unlock result: $unlocked")
                    
                    setResult(if (unlocked) RESULT_OK else RESULT_CANCELED)
                    finish()
                }

                override fun error(code: String, message: String?, details: Any?) {
                    Log.e(TAG, "Unlock error: $code - $message")
                    setResult(RESULT_CANCELED)
                    finish()
                }

                override fun notImplemented() {
                    Log.e(TAG, "Method not implemented")
                    setResult(RESULT_CANCELED)
                    finish()
                }
            }
        )
    }

    override fun onDestroy() {
        flutterEngine?.destroy()
        super.onDestroy()
    }
}