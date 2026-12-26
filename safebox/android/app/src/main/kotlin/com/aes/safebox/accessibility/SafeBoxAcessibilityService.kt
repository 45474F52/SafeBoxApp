package com.aes.safebox.accessibility

import android.accessibilityservice.AccessibilityService
import android.annotation.SuppressLint
import android.content.Intent
import android.content.SharedPreferences
import android.os.Handler
import android.os.Looper
import android.os.SystemClock
import android.view.accessibility.AccessibilityEvent
import android.view.accessibility.AccessibilityNodeInfo
import android.view.accessibility.AccessibilityWindowInfo
import android.widget.Toast
import com.aes.safebox.MainActivity
import com.aes.safebox.R
import com.aes.safebox.autofill.AutofillBridge
import com.aes.safebox.autofill.PasswordEntry
import com.aes.safebox.autofill.VaultReader
import java.util.concurrent.Executors

@SuppressLint("AccessibilityPolicy")
class SafeBoxAccessibilityService : AccessibilityService() {
  private var vaultReader: VaultReader? = null
  private var overlay: AccessibilityOverlayManager? = null
  private val main = Handler(Looper.getMainLooper())
  private val executor = Executors.newSingleThreadExecutor()
  private var targetPackage: String? = null
  private var panelSession = 0
  private var suppressIconUntil = 0L
  private var prefsListener: SharedPreferences.OnSharedPreferenceChangeListener? = null

  private val blacklist = setOf(
    "com.android.systemui",
    "com.android.settings",
    "com.android.permissioncontroller",
    "com.google.android.permissioncontroller",
    "com.android.packageinstaller",
    "com.google.android.packageinstaller",
  )

  override fun onServiceConnected() {
    try {
      super.onServiceConnected()

      vaultReader = AutofillBridge.ensure(this)
      overlay = AccessibilityOverlayManager(
        service = this,
        onIconTapped = ::onIconTapped,
        onEntrySelected = ::onEntrySelected,
        onOpenApp = ::openApp,
        onPanelClosed = ::onPanelClosed,
      )

      val listener = SharedPreferences.OnSharedPreferenceChangeListener { _, key ->
        if (key == AccessibilityPrefs.KEY_ENABLED && !AccessibilityPrefs.isEnabled(this)) {
          main.post {
            targetPackage = null
            overlay?.hideAll()
          }
        }
      }
      AccessibilityPrefs.prefs(this).registerOnSharedPreferenceChangeListener(listener)
      prefsListener = listener

      android.util.Log.i("SafeBoxAccessibility", "Service connected successfully")
    } catch (e: Exception) {
      android.util.Log.e("SafeBoxAccessibility", "onServiceConnected failed", e)
      // Не вызываем disableSelf() - система сама обработает ошибку
    }
  }

  override fun onAccessibilityEvent(event: AccessibilityEvent?) {
    try {
      if (event == null) return
      val ov = overlay ?: return

      if (!AccessibilityPrefs.isEnabled(this)) {
        if (ov.isShowing) {
          targetPackage = null
          ov.hideAll()
        }
        return
      }

      val pkg = event.packageName?.toString() ?: return
      if (pkg == packageName) return

      val type = event.eventType
      if (type == AccessibilityEvent.TYPE_VIEW_FOCUSED) {
        handleViewFocused(ov, pkg, event.source)
      } else if (type == AccessibilityEvent.TYPE_WINDOW_STATE_CHANGED) {
        handleWindowStateChanged(ov, pkg, event.windowId)
      }
    } catch (e: Exception) {
      android.util.Log.e("SafeBoxAccessibility", "onAccessibilityEvent failed", e)
      // Не даем исключению всплыть - система может пометить сервис как "некорректный"
    }
  }

  private fun handleViewFocused(
    ov: AccessibilityOverlayManager,
    pkg: String,
    source: AccessibilityNodeInfo?,
  ) {
    if (isBlacklisted(pkg)) {
      clearTarget()
      return
    }

    if (source != null && AccessibilityNodeFinder.isFillableField(source)) {
      targetPackage = pkg
      if (!ov.isPanelShowing && iconAllowed()) ov.showIcon()
    } else if (pkg == targetPackage && !ov.isPanelShowing) {
      clearTarget()
    }
  }

  private fun handleWindowStateChanged(
    ov: AccessibilityOverlayManager,
    pkg: String,
    windowId: Int,
  ) {
    if (isBlacklisted(pkg)) {
      clearTarget()
      return
    }

    if (!isApplicationWindow(windowId)) return

    ov.hidePanel()
    val root = rootInActiveWindow
    val focused = root?.let { AccessibilityNodeFinder.findFocusedEditable(it) }

    if (root != null && focused != null && root.packageName?.toString() == pkg) {
      targetPackage = pkg
      if (iconAllowed()) ov.showIcon()
    } else {
      clearTarget()
    }
  }

  override fun onInterrupt() {
    try {
      targetPackage = null
      overlay?.hideAll()
      android.util.Log.i("SafeBoxAccessibility", "Service interrupted")
    } catch (e: Exception) {
      android.util.Log.e("SafeBoxAccessibility", "onInterrupt failed", e)
    }
  }

  override fun onConfigurationChanged(newConfig: android.content.res.Configuration) {
    try {
      super.onConfigurationChanged(newConfig)
      overlay?.hideAll()
    } catch (e: Exception) {
      android.util.Log.e("SafeBoxAccessibility", "onConfigurationChanged failed", e)
    }
  }

  override fun onUnbind(intent: Intent?): Boolean {
    try {
      cleanup()
      android.util.Log.i("SafeBoxAccessibility", "Service unbound")
    } catch (e: Exception) {
      android.util.Log.e("SafeBoxAccessibility", "onUnbind failed", e)
    }
    return super.onUnbind(intent)
  }

  override fun onDestroy() {
    try {
      cleanup()
      android.util.Log.i("SafeBoxAccessibility", "Service destroyed")
    } catch (e: Exception) {
      android.util.Log.e("SafeBoxAccessibility", "onDestroy failed", e)
    }
    super.onDestroy()
  }

  private fun cleanup() {
    try {
      prefsListener?.let {
        AccessibilityPrefs.prefs(this).unregisterOnSharedPreferenceChangeListener(it)
      }
      prefsListener = null
      targetPackage = null

      // Гарантированно удаляем overlay в main thread
      main.post {
        try {
          overlay?.hideAll()
          overlay = null
        } catch (e: Exception) {
          android.util.Log.e("SafeBoxAccessibility", "cleanup overlay failed", e)
        }
      }

      executor.shutdownNow()
    } catch (e: Exception) {
      android.util.Log.e("SafeBoxAccessibility", "cleanup failed", e)
    }
  }

  private fun clearTarget() {
    targetPackage = null
    overlay?.hideAll()
  }

  private fun iconAllowed(): Boolean =
    AccessibilityPrefs.isEnabled(this) && SystemClock.elapsedRealtime() >= suppressIconUntil

  private fun isBlacklisted(pkg: String): Boolean = pkg == packageName || pkg in blacklist

  private fun isApplicationWindow(windowId: Int): Boolean {
    val window = windows.firstOrNull { it.id == windowId } ?: return true
    return window.type == AccessibilityWindowInfo.TYPE_APPLICATION
  }

  private fun targetRoot(pkg: String): AccessibilityNodeInfo? {
    for (window in windows) {
      if (window.type != AccessibilityWindowInfo.TYPE_APPLICATION) continue
      val root = window.root ?: continue
      if (root.packageName?.toString() == pkg) return root
    }
    val active = rootInActiveWindow ?: return null
    return if (active.packageName?.toString() == pkg) active else null
  }

  private fun onIconTapped() {
    val ov = overlay ?: return
    val pkg = targetPackage ?: return
    ov.hideIcon()
    val session = ++panelSession
    ov.showPanel(AccessibilityOverlayManager.PanelState.Loading)
    executor.execute {
      val state = try {
        buildPanelState(pkg)
      } catch (_: Exception) {
        AccessibilityOverlayManager.PanelState.Entries(emptyList())
      }
      main.post {
        if (session == panelSession && ov.isPanelShowing) ov.showPanel(state)
      }
    }
  }

  private fun buildPanelState(pkg: String): AccessibilityOverlayManager.PanelState {
    val reader = vaultReader
      ?: return AccessibilityOverlayManager.PanelState.Locked
    if (!reader.isUnlocked()) return AccessibilityOverlayManager.PanelState.Locked

    val root = targetRoot(pkg)
    val domain = root?.let { AccessibilityNodeFinder.browserDomain(it, pkg) }
    val matched = reader.getPasswordsForDomain(domain ?: pkg)
    val entries = matched.ifEmpty { reader.getAllPasswords() }
    return AccessibilityOverlayManager.PanelState.Entries(entries)
  }

  private fun onPanelClosed() {
    if (targetPackage != null && iconAllowed()) overlay?.showIcon()
  }

  private fun onEntrySelected(entry: PasswordEntry) {
    val ov = overlay ?: return
    val pkg = targetPackage
    ov.hideAll()
    panelSession++
    suppressIconUntil = SystemClock.elapsedRealtime() + 1200
    if (pkg == null) return

    val root = targetRoot(pkg)
    val ok = root != null &&
      AccessibilityFiller.fill(this, root, entry.login, entry.password)
    if (!ok) {
      Toast.makeText(
        this,
        R.string.accessibility_fill_failed,
        Toast.LENGTH_SHORT,
      ).show()
    }
  }

  private fun openApp() {
    overlay?.hideAll()
    targetPackage = null
    suppressIconUntil = SystemClock.elapsedRealtime() + 1200
    try {
      startActivity(
        Intent(this, MainActivity::class.java)
          .addFlags(Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_SINGLE_TOP),
      )
    } catch (_: Exception) {
    }
  }
}
