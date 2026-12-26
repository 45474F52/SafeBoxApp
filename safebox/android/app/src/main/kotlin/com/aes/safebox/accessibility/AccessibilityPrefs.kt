package com.aes.safebox.accessibility

import android.content.ComponentName
import android.content.Context
import android.content.SharedPreferences
import android.provider.Settings
import android.text.TextUtils
import androidx.core.content.edit

/**
 * Флаг «использовать accessibility-автозаполнение» и позиция иконки.
 * Тот же prefs-файл, что у AutofillBridge, но без правок самого бриджа.
 */
object AccessibilityPrefs {

    private const val PREFS = "safebox_autofill"
    const val KEY_ENABLED = "accessibility_autofill_enabled"
    private const val KEY_ICON_Y = "accessibility_icon_y"
    private const val KEY_ICON_LEFT = "accessibility_icon_left"

    fun prefs(ctx: Context): SharedPreferences =
        ctx.applicationContext.getSharedPreferences(PREFS, Context.MODE_PRIVATE)

    fun isEnabled(ctx: Context): Boolean = prefs(ctx).getBoolean(KEY_ENABLED, false)

    fun setEnabled(ctx: Context, enabled: Boolean) {
        prefs(ctx).edit { putBoolean(KEY_ENABLED, enabled) }
    }

    fun iconY(ctx: Context): Int = prefs(ctx).getInt(KEY_ICON_Y, -1)

    fun iconLeft(ctx: Context): Boolean = prefs(ctx).getBoolean(KEY_ICON_LEFT, false)

    fun saveIconPosition(ctx: Context, y: Int, left: Boolean) {
        prefs(ctx).edit {
            putInt(KEY_ICON_Y, y)
            putBoolean(KEY_ICON_LEFT, left)
        }
    }

    /** Включён ли сервис в системных настройках специальных возможностей. */
    fun isServiceEnabled(ctx: Context): Boolean {
        val expected = ComponentName(ctx, SafeBoxAccessibilityService::class.java)
        val raw = Settings.Secure.getString(
            ctx.contentResolver,
            Settings.Secure.ENABLED_ACCESSIBILITY_SERVICES,
        ) ?: return false
        val splitter = TextUtils.SimpleStringSplitter(':')
        splitter.setString(raw)
        for (entry in splitter) {
            val component = ComponentName.unflattenFromString(entry) ?: continue
            if (component == expected) return true
        }
        return false
    }
}