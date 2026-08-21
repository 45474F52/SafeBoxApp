package com.aes.safebox.autofill

import android.app.PendingIntent
import android.content.Intent
import android.os.CancellationSignal
import android.service.autofill.AutofillService
import android.service.autofill.Dataset
import android.service.autofill.FillCallback
import android.service.autofill.FillRequest
import android.service.autofill.FillResponse
import android.service.autofill.Presentations
import android.service.autofill.SaveCallback
import android.service.autofill.SaveRequest
import android.text.InputType
import android.view.autofill.AutofillId
import android.view.autofill.AutofillValue
import android.widget.RemoteViews
import com.aes.safebox.R
import java.security.SecureRandom

class SafeBoxAutofillService : AutofillService() {
    companion object {
        private const val DEFAULT_PASSWORD_LENGTH = 16
    }

    override fun onCreate() {
        super.onCreate()
        CryptoRepository.init(applicationContext)
    }

    override fun onFillRequest(
        request: FillRequest,
        cancellationSignal: CancellationSignal,
        callback: FillCallback
    ) {
        val masterKey = CryptoRepository.getMasterKey()
        val generationId = CryptoRepository.getGenerationId()
        if (masterKey == null || generationId == null) {
            showUnlockDialog(callback)
            return
        }

        val hints = AutofillMatcher.extractHints(request)
        if (hints.usernameIds.isEmpty() && hints.passwordIds.isEmpty()) {
            callback.onSuccess(null)
            return
        }

        val credentials = CredentialRepository.loadCredentials(
            this,
            masterKey,
            generationId
        )
        val matched = AutofillMatcher.findMatchingCredentials(credentials, hints)

        if (matched.isEmpty()) {
            callback.onSuccess(null)
        } else {
            callback.onSuccess(buildFillResponse(matched, hints))
        }
    }

    override fun onSaveRequest(request: SaveRequest, callback: SaveCallback) {
        val masterKey = CryptoRepository.getMasterKey()
        val generationId = CryptoRepository.getGenerationId()

        if (masterKey == null || generationId == null) {
            callback.onFailure(getString(R.string.error_vault_locked))
            return
        }

        try {
            val structure = request.fillContexts.last().structure
            val credentials = extractCredentialsFromStructure(structure)

            if (credentials != null) {
                CredentialRepository.saveCredential(this, credentials, masterKey, generationId)
                callback.onSuccess()
            } else {
                callback.onFailure(getString(R.string.error_extraction_failed))
            }
        } catch (e: Exception) {
            callback.onFailure("Saving error: ${e.message}")
        }
    }

    private fun extractCredentialsFromStructure(structure: android.app.assist.AssistStructure): Credential? {
        var url: String? = null
        var login: String? = null
        var password: String? = null

        for (i in 0 until structure.windowNodeCount) {
            val windowNode = structure.getWindowNodeAt(i)
            traverseViewNode(windowNode.rootViewNode) { node ->
                node.webDomain?.let { domain ->
                    url = "https://$domain"
                }

                node.hint?.let { hint ->
                    if (hint.contains("http", ignoreCase = true)) {
                        url = hint
                    }
                }

                node.autofillHints?.forEach { hint ->
                    when {
                        hint.contains("username", ignoreCase = true) ||
                                hint.contains("email", ignoreCase = true) -> {
                            node.autofillValue?.textValue?.toString()?.let {
                                if (it.isNotEmpty()) login = it
                            }
                        }
                        hint.contains("password", ignoreCase = true) -> {
                            node.autofillValue?.textValue?.toString()?.let {
                                if (it.isNotEmpty()) password = it
                            }
                        }
                    }
                }

                val inputType = node.inputType
                when {
                    inputType and InputType.TYPE_TEXT_VARIATION_EMAIL_ADDRESS != 0 -> {
                        if (login == null) {
                            node.autofillValue?.textValue?.toString()?.let {
                                if (it.isNotEmpty()) login = it
                            }
                        }
                    }
                    inputType and InputType.TYPE_TEXT_VARIATION_PASSWORD != 0 ||
                            inputType and InputType.TYPE_TEXT_VARIATION_WEB_PASSWORD != 0 -> {
                        if (password == null) {
                            node.autofillValue?.textValue?.toString()?.let {
                                if (it.isNotEmpty()) password = it
                            }
                        }
                    }
                }
            }
        }

        if (login.isNullOrBlank() || password.isNullOrBlank()) {
            return null
        }

        return Credential(
            id = java.util.UUID.randomUUID().toString(),
            url = url,
            login = login,
            password = password,
            description = "",
            tags = emptyList(),
            totpSecret = null
        )
    }

    private fun traverseViewNode(
        node: android.app.assist.AssistStructure.ViewNode,
        action: (android.app.assist.AssistStructure.ViewNode) -> Unit
    ) {
        action(node)
        for (i in 0 until node.childCount) {
            node.getChildAt(i)?.let { traverseViewNode(it, action) }
        }
    }

    private fun showUnlockDialog(callback: FillCallback) {
        val presentation = RemoteViews(packageName, R.layout.autofill_unlock).apply {
            setTextViewText(
                R.id.title,
                getString(R.string.autofill_vault_locked))
            setTextViewText(
                R.id.subtitle,
                getString(R.string.autofill_tap_to_unlock))
        }

        val intent = Intent(this, AutofillUnlockActivity::class.java)
        val pendingIntent = PendingIntent.getActivity(
            this,
            0,
            intent,
            PendingIntent.FLAG_IMMUTABLE or PendingIntent.FLAG_CANCEL_CURRENT
        )
        presentation.setOnClickPendingIntent(R.id.unlock_button, pendingIntent)

        val response = if (android.os.Build.VERSION.SDK_INT >=
            android.os.Build.VERSION_CODES.TIRAMISU) {
            FillResponse.Builder().setAuthentication(
                arrayOf<AutofillId>(),
                pendingIntent.intentSender,
                Presentations.Builder().setDialogPresentation(presentation).build()
            ).build()
        } else {
            @Suppress("DEPRECATION")
            FillResponse.Builder().setAuthentication(
                arrayOf<AutofillId>(),
                pendingIntent.intentSender,
                presentation
            ).build()
        }
        callback.onSuccess(response)
    }

    private fun buildFillResponse(
        credentials: List<Credential>,
        hints: AutofillHints
    ): FillResponse {
        val builder = FillResponse.Builder()
        credentials.forEach { credential ->
            val datasetBuilder = Dataset.Builder()
            hints.usernameIds.forEach { id ->
                @Suppress("DEPRECATION")
                datasetBuilder.setValue(
                    id,
                    AutofillValue.forText(credential.login),
                    createPresentation(
                        credential.login,
                        credential.url ?: getString(R.string.autofill_no_url)
                    )
                )
            }
            hints.passwordIds.forEach { id ->
                @Suppress("DEPRECATION")
                datasetBuilder.setValue(
                    id,
                    AutofillValue.forText(credential.password),
                    createPresentation(credential.login, "••••••••")
                )
            }
            builder.addDataset(datasetBuilder.build())
        }
        builder.addDataset(buildPasswordGeneratorDataset(hints))
        return builder.build()
    }

    private fun createPresentation(
        title: String,
        subtitle: String
    ): RemoteViews = RemoteViews(packageName, R.layout.autofill_item).apply {
        setTextViewText(R.id.title, title)
        setTextViewText(R.id.subtitle, subtitle)
    }

    private fun buildPasswordGeneratorDataset(hints: AutofillHints): Dataset {
        val generated = generateSecurePassword()
        val datasetBuilder = Dataset.Builder()
        hints.passwordIds.forEach { id ->
            @Suppress("DEPRECATION")
            datasetBuilder.setValue(
                id,
                AutofillValue.forText(generated),
                RemoteViews(packageName, R.layout.autofill_item).apply {
                    setTextViewText(
                        R.id.title,
                        getString(R.string.autofill_generate_password)
                    )
                    setTextViewText(R.id.subtitle, generated)
                }
            )
        }
        return datasetBuilder.build()
    }

    private fun generateSecurePassword(): String {
        val chars = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789!@#$%^&*()_+-="
        val random = SecureRandom()
        return (1..DEFAULT_PASSWORD_LENGTH).map {
            chars[random.nextInt(chars.length)]
        }.joinToString("")
    }
}