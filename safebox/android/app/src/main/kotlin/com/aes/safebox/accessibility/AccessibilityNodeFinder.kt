package com.aes.safebox.accessibility

import android.text.InputType
import android.view.accessibility.AccessibilityNodeInfo

/** Поиск полей и домена браузера в дереве AccessibilityNodeInfo. */
object AccessibilityNodeFinder {

    private const val MAX_NODES = 3000

    private val BROWSER_PACKAGES = setOf(
        "com.android.chrome", "com.chrome.beta", "com.chrome.dev", "com.chrome.canary",
        "org.mozilla.firefox", "org.mozilla.firefox_beta", "org.mozilla.fenix",
        "org.mozilla.focus",
        "com.microsoft.emmx",
        "com.opera.browser", "com.opera.browser.beta", "com.opera.mini.native", "com.opera.gx",
        "com.yandex.browser", "com.yandex.browser.beta",
        "com.brave.browser",
        "com.sec.android.app.sbrowser",
        "com.duckduckgo.mobile.android",
        "com.vivaldi.browser",
        "com.kiwibrowser.browser",
    )

    private val URL_ID_MARKERS = listOf(
        "url_bar", "url_field", "url_text", "url_view", "url_edit",
        "omnibox", "omnibar", "address_bar", "addressbar", "location_bar",
    )

    private val USERNAME_MARKERS = listOf(
        "username", "user", "login", "email", "e-mail", "account", "nickname",
        "логин", "почта", "пользователь",
    )

    data class FillTargets(
        val username: AccessibilityNodeInfo?,
        val password: AccessibilityNodeInfo?,
    )

    fun isFillableField(node: AccessibilityNodeInfo): Boolean {
        if (!node.isEnabled || !node.isVisibleToUser) return false
        if (node.isPassword) return true
        if (!node.isEditable) return false
        val inputType = node.inputType
      return !(inputType != 0 &&
              (inputType and InputType.TYPE_MASK_CLASS) != InputType.TYPE_CLASS_TEXT)
    }

    fun isPasswordNode(node: AccessibilityNodeInfo): Boolean {
        if (node.isPassword) return true
        val inputClass = node.inputType and InputType.TYPE_MASK_CLASS
        val variation = node.inputType and InputType.TYPE_MASK_VARIATION
        if (inputClass == InputType.TYPE_CLASS_TEXT) {
            if (variation == InputType.TYPE_TEXT_VARIATION_PASSWORD ||
                variation == InputType.TYPE_TEXT_VARIATION_WEB_PASSWORD ||
                variation == InputType.TYPE_TEXT_VARIATION_VISIBLE_PASSWORD
            ) {
                return true
            }
        }
        return inputClass == InputType.TYPE_CLASS_NUMBER &&
            variation == InputType.TYPE_NUMBER_VARIATION_PASSWORD
    }

    fun findFocusedEditable(root: AccessibilityNodeInfo): AccessibilityNodeInfo? =
        root.findFocus(AccessibilityNodeInfo.FOCUS_INPUT)?.takeIf { isFillableField(it) }

    fun findFillTargets(root: AccessibilityNodeInfo): FillTargets {
        val fields = collectEditable(root)
        val password = fields.firstOrNull { isPasswordNode(it) }
        if (password != null) {
            val index = fields.indexOf(password)
            val before = fields.subList(0, index)
            val username = before.lastOrNull { hasUsernameMarkers(it) } ?: before.lastOrNull()
            return FillTargets(username = username, password = password)
        }
        // Поля пароля нет — заполняем логин в сфокусированное поле.
        return FillTargets(username = findFocusedEditable(root), password = null)
    }

    /** Домен из адресной строки известного браузера. Null — не извлекли. */
    fun browserDomain(root: AccessibilityNodeInfo, packageName: String): String? {
        if (packageName !in BROWSER_PACKAGES) return null
        var result: String? = null
        walk(root, intArrayOf(0)) { node ->
            val id = node.viewIdResourceName?.lowercase() ?: ""
            if (URL_ID_MARKERS.none { id.contains(it) }) return@walk false
            val raw = node.text?.toString() ?: node.contentDescription?.toString()
            val host = sanitizeHost(raw)
            if (host != null && host.contains('.')) {
                result = host
                true
            } else {
                false
            }
        }
        return result
    }

    /** Только host: без схемы, credentials, порта, path/query. */
    fun sanitizeHost(raw: String?): String? {
        var value = raw?.trim()?.lowercase() ?: return null
        if (value.isEmpty() || value.length > 2048) return null
        value = value.substringAfter("://", value)

        for (separator in charArrayOf('/', '?', '#')) {
          value = value.substringBefore(separator)
        }

        value = value.substringAfterLast('@')
        if (value.startsWith("[")) {
            val end = value.indexOf(']')
            if (end < 0) return null
            value = value.substring(1, end)
        } else {
            value = value.substringBefore(':')
        }
        value = value.removePrefix("www.")
        if (value.isEmpty() || value.length > 253) return null

        if (!value.all {
            it in 'a'..'z' ||
              it in '0'..'9' ||
              it == '.' ||
              it == '-' }) return null

        if (value.startsWith(".") ||
          value.endsWith(".") ||
          value.contains("..")) return null

        return value
    }

    private fun collectEditable(root: AccessibilityNodeInfo): List<AccessibilityNodeInfo> {
        val out = mutableListOf<AccessibilityNodeInfo>()
        walk(root, intArrayOf(0)) { node ->
            if (isFillableField(node)) out.add(node)
            false
        }
        return out
    }

    private fun hasUsernameMarkers(node: AccessibilityNodeInfo): Boolean {
        val markers = buildString {
            node.viewIdResourceName?.let { append(it).append(' ') }
          node.hintText?.let { append(it).append(' ') }
          node.contentDescription?.let { append(it) }
        }.lowercase()
        return USERNAME_MARKERS.any { markers.contains(it) }
    }

    /** DFS в порядке документа с лимитом узлов. Visit=true — остановить обход. */
    private fun walk(
        node: AccessibilityNodeInfo?,
        counter: IntArray,
        visit: (AccessibilityNodeInfo) -> Boolean,
    ): Boolean {
        if (node == null || counter[0] >= MAX_NODES) return false
        counter[0]++
        if (visit(node)) return true
        for (i in 0 until node.childCount) {
            if (walk(node.getChild(i), counter, visit)) return true
        }
        return false
    }
}
