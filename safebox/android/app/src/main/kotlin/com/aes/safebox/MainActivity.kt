package com.aes.safebox

import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import com.aes.safebox.autofill.CryptoRepository

class MainActivity : FlutterActivity() {
    companion object {
        private const val CHANNEL = "safebox/autofill_bridge"
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        CryptoRepository.init(applicationContext)

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "saveMasterKey" -> {
                        val key = call.argument<ByteArray>("key")
                        val generationId = call.argument<String>("generationId")

                        if (key != null && generationId != null) {
                            CryptoRepository.saveMasterKey(key, generationId)
                            result.success(true)
                        } else {
                            result.error(
                                "INVALID_ARG",
                                "Key or generationId is null",
                                null
                            )
                        }
                    }
                    "clearMasterKey" -> {
                        CryptoRepository.clearMasterKey()
                        result.success(true)
                    }
                    else -> result.notImplemented()
                }
            }
    }
}