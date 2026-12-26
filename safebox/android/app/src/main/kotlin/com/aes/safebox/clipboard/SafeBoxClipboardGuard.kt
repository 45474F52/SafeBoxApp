package com.aes.safebox.clipboard

import android.content.ClipData
import android.content.ClipDescription
import android.content.ClipboardManager
import android.content.Context
import android.os.Build
import android.os.Handler
import android.os.Looper
import android.os.PersistableBundle
import android.util.Log

/**
 * Нативный guard буфера обмена.
 *
 * - EXTRA_IS_SENSITIVE = true скрывает превью в системном чипе/клавиатуре.
 * - Таймер живёт в том же процессе, что и Foreground Service приложения.
 *   Пока FGS активен — процесс не умирает, Handler тикает надёжно.
 * - Если пользователь сам убьёт приложение (Force Stop / свайп из recents с
 *   остановкой FGS) — pending теряется. Это осознанный компромисс.
 * - В foreground safe-режим сравнивает SHA-256 буфера с сохранённым; если
 *   пользователь скопировал что-то новое — pending clear отменяется.
 * - В фоне (Android 10+) чтение буфера платформой запрещено —
 *   safe-режим автоматически fallback-ит на слепую очистку.
 *
 * Singleton: инициализируется в MainActivity, используется также из
 * AccessibilityFiller (autofill через paste).
 */
object SafeBoxClipboardGuard {

  private const val TAG = "SafeBoxClipboard"
  private const val CLIP_LABEL = "SafeBox"

  private val main = Handler(Looper.getMainLooper())

  private var appContext: Context? = null
  private var clipboardManager: ClipboardManager? = null

  // Настройки (приходят из Dart applyConfig).
  private var clearEnabled: Boolean = false
  private var ttlMs: Long = 30_000L
  private var aggressive: Boolean = false

  // Текущее pending-состояние (в RAM).
  private var pendingHash: String? = null
  private var clearRunnable: Runnable? = null

  // Слушатель системных изменений буфера. Регистрируем один раз.
  private val clipListener = ClipboardManager.OnPrimaryClipChangedListener {
    val hash = pendingHash ?: return@OnPrimaryClipChangedListener
    if (isForeground()) {
      val current = clipboardManager?.primaryClip?.getItemAt(0)?.text?.toString()
      if (current != null && hash != sha256(current)) {
        cancelPendingClear()
      }
    }
    // В фоне Android 10+ getPrimaryClip() выбросит SecurityException — игнорируем.
  }

  fun attach(ctx: Context) {
    appContext = ctx.applicationContext
    clipboardManager = ctx.getSystemService(Context.CLIPBOARD_SERVICE) as? ClipboardManager
    clipboardManager?.addPrimaryClipChangedListener(clipListener)
  }

  fun detach() {
    clipboardManager?.removePrimaryClipChangedListener(clipListener)
    cancelPendingClear()
    appContext = null
    clipboardManager = null
  }

  /**
   * Копирование sensitive-значения. Ставит EXTRA_IS_SENSITIVE, запоминает хэш
   * и планирует очистку. Предыдущий pending отменяется.
   *
   * [ttlOverrideMs] используется AccessibilityFiller (paste: 1 сек).
   */
  @Suppress("UsePropertyAccessSyntax")
  fun copySensitive(text: String, ttlOverrideMs: Long? = null) {
    val manager = clipboardManager ?: return

    val clip = ClipData.newPlainText(CLIP_LABEL, text)
    if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
      clip.description.extras = PersistableBundle().apply {
        putBoolean(ClipDescription.EXTRA_IS_SENSITIVE, true)
      }
    } else if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
      clip.description.extras = PersistableBundle().apply {
        putBoolean("android.content.extra.IS_SENSITIVE", true)
      }
    }

    manager.setPrimaryClip(clip)

    val effectiveTtl = ttlOverrideMs ?: if (clearEnabled) ttlMs else null
    if (effectiveTtl != null && effectiveTtl > 0) {
      cancelPendingClear()
      pendingHash = sha256(text)
      scheduleClear(effectiveTtl)
    }
  }

  fun applyConfig(enabled: Boolean, ttlMs: Long, aggressive: Boolean) {
    this.clearEnabled = enabled
    this.ttlMs = ttlMs.coerceIn(10_000L, 120_000L)
    this.aggressive = aggressive
  }

  fun cancelPendingClear() {
    clearRunnable?.let { main.removeCallbacks(it) }
    clearRunnable = null
    pendingHash = null
  }

  // --- Timer ---------------------------------------------------------------

  private fun scheduleClear(afterMs: Long) {
    val isAggressive = aggressive
    val expectedHash = pendingHash ?: return
    val runnable = Runnable {
      performClear(expectedHash, isAggressive)
      clearRunnable = null
    }
    clearRunnable = runnable
    main.postDelayed(runnable, afterMs)
  }

  private fun performClear(expectedHash: String, isAggressive: Boolean) {
    // Если pending уже отменён (например, пользователь скопировал новое),
    // runnable должен был быть удалён, но на всякий случай проверяем.
    if (pendingHash != expectedHash) return

    pendingHash = null

    val manager = clipboardManager ?: return
    try {
      if (isAggressive || !isForeground()) {
        clearClipboard(manager)
        return
      }
      val current = manager.primaryClip?.getItemAt(0)?.text?.toString()
      if (current != null && sha256(current) == expectedHash) {
        clearClipboard(manager)
      }
    } catch (e: Exception) {
      Log.w(TAG, "performClear failed: ${e.javaClass.simpleName}")
    }
  }

  private fun clearClipboard(manager: ClipboardManager) {
    try {
      manager.clearPrimaryClip()
    } catch (e: Exception) {
      Log.w(TAG, "clearPrimaryClip failed: ${e.javaClass.simpleName}")
    }
  }

  // --- Utils ---------------------------------------------------------------

  private fun isForeground(): Boolean {
    val ctx = appContext ?: return false
    val am = ctx.getSystemService(Context.ACTIVITY_SERVICE) as? android.app.ActivityManager
      ?: return false
    val processes = am.runningAppProcesses ?: return false
    val me = ctx.applicationInfo.processName
    return processes.any {
      it.processName == me &&
        it.importance == android.app.ActivityManager.RunningAppProcessInfo.IMPORTANCE_FOREGROUND
    }
  }

  private fun sha256(text: String): String {
    val md = java.security.MessageDigest.getInstance("SHA-256")
    val bytes = md.digest(text.toByteArray(Charsets.UTF_8))
    return bytes.joinToString("") { "%02x".format(it) }
  }
}
