package com.aes.safebox.autofill

import android.app.assist.AssistStructure
import android.service.autofill.FillRequest
import android.view.autofill.AutofillId
import java.net.URI

data class AutofillHints(
    val url: String?,
    val packageName: String?,
    val usernameIds: List<AutofillId>,
    val passwordIds: List<AutofillId>
)

object AutofillMatcher {

    fun extractHints(request: FillRequest): AutofillHints {
        val structure = request.fillContexts.last().structure
        var url: String? = null
        val packageName = structure.activityComponent?.packageName
        val usernameIds = mutableListOf<AutofillId>()
        val passwordIds = mutableListOf<AutofillId>()

        for (i in 0 until structure.windowNodeCount) {
            val rootNode = structure.getWindowNodeAt(i).rootViewNode
            traverseNode(rootNode) { node ->
                node.webDomain?.let { url = "https://$it" }

                node.autofillHints?.forEach { hint ->
                    when {
                        hint.contains("username", ignoreCase = true) ||
                                hint.contains("email", ignoreCase = true) -> {
                            node.autofillId?.let { usernameIds.add(it) }
                        }
                        hint.contains("password", ignoreCase = true) -> {
                            node.autofillId?.let { passwordIds.add(it) }
                        }
                    }
                }

                if (node.inputType and android.text.InputType.TYPE_TEXT_VARIATION_PASSWORD != 0 ||
                    node.inputType and android.text.InputType.TYPE_TEXT_VARIATION_WEB_PASSWORD != 0) {
                    node.autofillId?.let { passwordIds.add(it) }
                }
            }
        }

        return AutofillHints(url, packageName, usernameIds, passwordIds)
    }

    fun findMatchingCredentials(
        credentials: List<Credential>,
        hints: AutofillHints
    ): List<Credential> {
        return credentials
            .asSequence()
            .map { it to calculateMatchScore(it, hints) }
            .filter { it.second > 0 }
            .sortedByDescending { it.second }
            .take(5)
            .map { it.first }
            .toList()
    }

    private fun calculateMatchScore(credential: Credential, hints: AutofillHints): Int {
        var score = 0

        if (hints.url != null && credential.url != null) {
            val credDomain = extractDomain(credential.url)
            val hintDomain = extractDomain(hints.url)

            when {
                credDomain == hintDomain -> score += 100
                hintDomain.endsWith(".$credDomain") -> score += 80
                credDomain.endsWith(".$hintDomain") -> score += 60
            }
        }

        if (hints.packageName != null && credential.url != null) {
            val credDomain = extractDomain(credential.url)
            if (hints.packageName.contains(credDomain.replace(".", ""))) {
                score += 90
            }
        }

        return score
    }

    private fun extractDomain(url: String): String {
        return try {
            URI(url).host?.removePrefix("www.")?.lowercase() ?: ""
        } catch (_: Exception) {
            url
                .removePrefix("https://")
                .removePrefix("http://")
                .removePrefix("www.")
                .split("/")
                .first()
                .lowercase()
        }
    }

    private fun traverseNode(
        node: AssistStructure.ViewNode,
        action: (AssistStructure.ViewNode) -> Unit
    ) {
        action(node)
        for (i in 0 until node.childCount) {
            traverseNode(node.getChildAt(i), action)
        }
    }
}