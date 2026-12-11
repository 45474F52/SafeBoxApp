package com.aes.safebox

import android.content.Intent

class ShortcutIntentHandler {
    companion object {
        private const val SCHEME = "safebox"
        private val ALLOWED_PATHS = setOf("scan-qr", "new-password", "sync")
    }

    var pendingShortcut: String? = null
        private set

    fun handleIntent(intent: Intent?): String? {
        val path = extractShortcut(intent) ?: return null
        pendingShortcut = path
        // Гасим data/action, чтобы recreate не повторил действие
        intent?.let {
            it.data = null
            it.action = Intent.ACTION_MAIN
        }
        return path
    }

    private fun extractShortcut(intent: Intent?): String? {
        if (intent == null || intent.action != Intent.ACTION_VIEW) return null
        val uri = intent.data ?: return null
        if (uri.scheme != SCHEME) return null
        val path = uri.host ?: uri.path?.trimStart('/') ?: return null
        return if (path in ALLOWED_PATHS) path else null
    }

    fun consumePending(): String? {
        val path = pendingShortcut
        pendingShortcut = null
        return path
    }

    fun reset() {
        pendingShortcut = null
    }
}