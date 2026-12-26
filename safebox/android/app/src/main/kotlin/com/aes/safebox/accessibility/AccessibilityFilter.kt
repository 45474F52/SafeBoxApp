package com.aes.safebox.accessibility

import android.content.ClipData
import android.content.ClipDescription
import android.content.ClipboardManager
import android.content.Context
import android.os.Build
import android.os.Bundle
import android.os.PersistableBundle
import android.view.accessibility.AccessibilityNodeInfo
import com.aes.safebox.clipboard.SafeBoxClipboardGuard

/** Заполнение полей. Значения не логируются. */
object AccessibilityFiller {

  private const val CLIP_LABEL = "SafeBox"
  // Для autofill-paste — сверхкороткий TTL: пользователь уже вставил,
  // в буфере пароль больше не нужен.
  private const val PASTE_CLEAR_DELAY_MS = 1000L

  fun fill(
    context: Context,
    root: AccessibilityNodeInfo,
    login: String,
    password: String,
  ): Boolean {
    val targets = AccessibilityNodeFinder.findFillTargets(root)
    val passwordNode = targets.password
    val usernameNode = targets.username

    val passwordFilled = passwordNode != null &&
      password.isNotEmpty() &&
      setFieldText(context, passwordNode, password)

    val usernameFilled = usernameNode != null &&
      login.isNotEmpty() &&
      setFieldText(context, usernameNode, login)

    return passwordFilled || usernameFilled
  }

  private fun setFieldText(
    context: Context,
    node: AccessibilityNodeInfo,
    value: String,
  ): Boolean = setText(node, value) || pasteFallback(context, node, value)

  private fun setText(node: AccessibilityNodeInfo, value: String): Boolean {
    val args = Bundle().apply {
      putCharSequence(
        AccessibilityNodeInfo.ACTION_ARGUMENT_SET_TEXT_CHARSEQUENCE,
        value,
      )
    }
    if (!node.performAction(AccessibilityNodeInfo.ACTION_SET_TEXT, args)) return false
    if (AccessibilityNodeFinder.isPasswordNode(node)) return true
    node.refresh()
    return node.text?.toString() == value
  }

  @Suppress("UsePropertyAccessSyntax")
  private fun pasteFallback(
    context: Context,
    node: AccessibilityNodeInfo,
    value: String,
  ): Boolean {
    val clipboard = context.getSystemService(Context.CLIPBOARD_SERVICE)
      as? ClipboardManager ?: return false

    val clip = ClipData.newPlainText(CLIP_LABEL, value)
    if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
      clip.description.extras = PersistableBundle().apply {
        putBoolean(ClipDescription.EXTRA_IS_SENSITIVE, true)
      }
    }

    return try {
      clipboard.setPrimaryClip(clip)
      node.performAction(AccessibilityNodeInfo.ACTION_FOCUS)
      val selection = Bundle().apply {
        putInt(AccessibilityNodeInfo.ACTION_ARGUMENT_SELECTION_START_INT, 0)
        putInt(
          AccessibilityNodeInfo.ACTION_ARGUMENT_SELECTION_END_INT,
          node.text?.length ?: 0,
        )
      }
      node.performAction(AccessibilityNodeInfo.ACTION_SET_SELECTION, selection)
      val ok = node.performAction(AccessibilityNodeInfo.ACTION_PASTE)
      SafeBoxClipboardGuard.copySensitive(value, PASTE_CLEAR_DELAY_MS)
      ok
    } catch (_: Exception) {
      false
    }
  }
}
