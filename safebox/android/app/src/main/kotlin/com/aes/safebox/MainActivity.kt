package com.aes.safebox

import android.content.ClipDescription
import android.content.ClipboardManager
import android.os.Build
import android.os.PersistableBundle
import android.view.WindowManager
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import com.aes.safebox.autofill.CryptoRepository

class MainActivity : FlutterActivity() {
    companion object {
        private const val CHANNEL = "safebox/autofill_bridge"
    }

    override fun onCreate(savedInstanceState: android.os.Bundle?) {
        super.onCreate(savedInstanceState)

        window.addFlags(WindowManager.LayoutParams.FLAG_SECURE)
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        ScreenshotService.configure(flutterEngine.dartExecutor.binaryMessenger, window)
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

    override fun onResume() {
        super.onResume()

        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
            val clipboard = getSystemService(CLIPBOARD_SERVICE) as ClipboardManager

            clipboard.addPrimaryClipChangedListener {
                val clip = clipboard.primaryClip ?: return@addPrimaryClipChangedListener

                if (clip.itemCount > 0) {
                    val extras = PersistableBundle().apply {
                        putBoolean(ClipDescription.EXTRA_IS_SENSITIVE, true)
                    }

                    val newDesc = ClipDescription(
                        clip.description.label,
                        clip.description.filterMimeTypes("")
                    )
                    newDesc.extras = extras
                    val newClip = android.content.ClipData(
                        newDesc,
                        clip.getItemAt(0)
                    )

                    for (i in 1 until clip.itemCount) {
                        newClip.addItem(clip.getItemAt(i))
                    }

                    clipboard.setPrimaryClip(newClip)
                }
            }
        }
    }
}