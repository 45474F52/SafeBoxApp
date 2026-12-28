package com.aes.safebox.privacy

import android.app.Activity
import android.content.Context
import android.os.Build
import android.view.LayoutInflater
import android.view.View
import android.view.ViewGroup
import android.view.WindowManager
import android.widget.FrameLayout
import androidx.core.content.edit
import com.aes.safebox.R
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

/**
 * Privacy cover поверх контента в onPause — ТОЛЬКО когда защита скриншотов
 * выключена (нет FLAG_SECURE). При включённой защите ничего не делаем:
 * система сама показывает чёрный/свой экран (это осознанное поведение).
 * FLAG_SECURE не трогаем.
 */
class PrivacyCoverManager(private val activity: Activity) {

  companion object {
    private const val CHANNEL = "safebox/privacy"
    private const val PREFS = "safebox_privacy"
    private const val KEY_ENABLED = "cover_enabled"
  }

  private val prefs =
    activity.getSharedPreferences(PREFS, Context.MODE_PRIVATE)
  private var cover: View? = null
  private var channel: MethodChannel? = null

  val isEnabled: Boolean
    get() = prefs.getBoolean(KEY_ENABLED, true)

  private val isSecure: Boolean
    get() = (activity.window.attributes.flags and
      WindowManager.LayoutParams.FLAG_SECURE) != 0

  fun applyRecentsProtection() {
    if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
      // Снапшот разрешён: при cover его снимает оверлей,
      // при защите — FLAG_SECURE даёт системный экран.
      activity.setRecentsScreenshotEnabled(true)
    }
  }

  fun onPaused() {
    // Защита скриншотов включена → cover не нужен (система сама скроет).
    if (!isEnabled || isSecure) return
    show()
  }

  fun onResumed() {
    hide()
  }

  fun show() {
    if (cover != null || !isEnabled || isSecure) return
    val root = activity.findViewById<FrameLayout>(android.R.id.content)
      ?: return
    val view = LayoutInflater.from(activity)
      .inflate(R.layout.privacy_cover, root, false)
    root.addView(
      view,
      ViewGroup.LayoutParams(
        ViewGroup.LayoutParams.MATCH_PARENT,
        ViewGroup.LayoutParams.MATCH_PARENT,
      ),
    )
    cover = view
  }

  fun hide() {
    val view = cover ?: return
    cover = null
    (view.parent as? ViewGroup)?.removeView(view)
  }

  fun attach(engine: FlutterEngine) {
    channel = MethodChannel(engine.dartExecutor.binaryMessenger, CHANNEL).apply {
      setMethodCallHandler { call, result ->
        when (call.method) {
          "setEnabled" -> {
            val enabled = call.argument<Boolean>("enabled") ?: true
            prefs.edit { putBoolean(KEY_ENABLED, enabled) }
            if (!enabled) hide()
            result.success(true)
          }
          "getEnabled" -> result.success(isEnabled)
          else -> result.notImplemented()
        }
      }
    }
  }

  fun detach() {
    hide()
    channel?.setMethodCallHandler(null)
    channel = null
  }
}
