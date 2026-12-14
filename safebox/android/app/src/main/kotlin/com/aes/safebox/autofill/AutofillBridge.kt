package com.aes.safebox.autofill

import android.content.Context
import android.content.SharedPreferences
import android.util.Base64
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel

object AutofillBridge {

    private const val CHANNEL = "safebox/autofill"
    private const val PREFS = "safebox_autofill"

    private var prefs: SharedPreferences? = null
    private var reader: VaultReader? = null
    private var channel: MethodChannel? = null
    private var saveHandler: ((SaveData) -> Unit)? = null

    fun ensure(ctx: Context): VaultReader {
        val p = prefs ?: ctx.applicationContext
            .getSharedPreferences(PREFS, Context.MODE_PRIVATE)
            .also { prefs = it }
        return reader ?: VaultReader(p).also { reader = it }
    }

    fun attach(engine: FlutterEngine, onSave: (SaveData) -> Unit) {
        saveHandler = onSave
        channel = MethodChannel(engine.dartExecutor.binaryMessenger, CHANNEL)
            .also { it.setMethodCallHandler(::onMethodCall) }
    }

    fun requestUnlock() {
        channel?.invokeMethod("requestUnlock", null)
    }

    fun requestSave(data: SaveData) {
        saveHandler?.invoke(data)
            ?: android.util.Log.w("SafeBoxAutofill", "save dropped: no handler")
    }

    private fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        val r = reader
        when (call.method) {
            "updateVaultKey" -> {
                val key = call.argument<String>("vaultKey")
                val dir = call.argument<String>("vaultDir")
                if (key == null || dir == null) {
                    result.error("INVALID_ARG", "vaultKey/vaultDir is null", null)
                    return
                }
                val bytes = Base64.decode(key, Base64.DEFAULT)
                try {
                    r?.storeVaultKey(bytes, dir)
                    result.success(true)
                } finally {
                    bytes.fill(0)
                }
            }

            "clearVaultKey" -> {
                r?.clearVaultKey()
                result.success(true)
            }

            "invalidateCache" -> {
                r?.invalidateCache()
                result.success(true)
            }

            else -> result.notImplemented()
        }
    }
}