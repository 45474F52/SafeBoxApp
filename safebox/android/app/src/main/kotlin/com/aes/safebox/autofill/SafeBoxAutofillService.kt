package com.aes.safebox.autofill

import android.app.PendingIntent
import android.app.assist.AssistStructure
import android.content.Intent
import android.content.IntentSender
import android.os.Build
import android.os.CancellationSignal
import android.service.autofill.*
import android.text.InputType
import android.view.View
import android.view.autofill.AutofillId
import android.view.autofill.AutofillValue
import android.widget.RemoteViews
import com.aes.safebox.MainActivity
import com.aes.safebox.R

class SafeBoxAutofillService : AutofillService() {

    private enum class FieldKind { USERNAME, PASSWORD, OTHER }

    private data class FieldInfo(
        val id: AutofillId,
        val kind: FieldKind,
        val hints: List<String>,
        val currentValue: String?,
        val editable: Boolean
    )


    private lateinit var vaultReader: VaultReader

    override fun onCreate() {
        super.onCreate()
        vaultReader = AutofillBridge.ensure(this)
    }

    override fun onFillRequest(
        request: FillRequest,
        cancellationSignal: CancellationSignal,
        callback: FillCallback
    ) {
        val structure = request.fillContexts.lastOrNull()?.structure
        android.util.Log.d(
            "SafeBoxAutofill",
            "onFillRequest: structure=${structure != null}, " +
                    "webDomain=${structure?.let { extractWebDomain(it) }}, " +
                    "fields=${structure?.let { collectFields(it).size }}"
        )
        if (structure == null) {
            callback.onSuccess(null)
            return
        } else {
            dumpStructure(structure)
        }

        val webDomain = extractWebDomain(structure)
        val fields = collectFields(structure)

        if (fields.isEmpty()) {
            callback.onSuccess(null)
            return
        }

        cancellationSignal.setOnCancelListener { }

        Thread {
            try {
                val passwords = if (webDomain != null) {
                    vaultReader.getPasswordsForDomain(webDomain)
                } else {
                    vaultReader.getAllPasswords()
                }

                when {
                    passwords.isNotEmpty() ->
                        callback.onSuccess(createFillResponse(passwords, fields))
                    !vaultReader.isUnlocked() ->
                        callback.onSuccess(createUnlockResponse(fields))
                    else ->
                        callback.onSuccess(null)
                }
            } catch (e: Exception) {
                callback.onFailure("Autofill failed: ${e.message}")
            }
        }.start()
    }

    override fun onSaveRequest(request: SaveRequest, callback: SaveCallback) {
        android.util.Log.d("SafeBoxAutofill", "onSaveRequest fired")
        val structure = request.fillContexts.lastOrNull()?.structure ?: run {
            callback.onSuccess()
            return
        }

        val data = extractSaveData(structure)
        if (data == null) {
            callback.onSuccess()
            return
        }

        AutofillBridge.requestSave(data)
        callback.onSuccess()
    }

    // --- Обход дерева ---

    private fun dumpStructure(structure: AssistStructure) {
        for (i in 0 until structure.windowNodeCount) {
            dumpNode(
                structure.getWindowNodeAt(i).rootViewNode,
                depth = 0
            )
        }
    }

    private fun dumpNode(
        node: AssistStructure.ViewNode,
        depth: Int
    ) {
        val hints = node.autofillHints
            ?.joinToString(prefix = "[", postfix = "]")
            ?: "[]"

        val textLength = node.text?.length ?: 0

        android.util.Log.d(
            "SafeBoxAutofill",
            "node depth=$depth " +
                    "class=${node.className} " +
                    "id=${node.idEntry} " +
                    "aid=${node.autofillId != null} " +
                    "hints=$hints " +
                    "inputType=0x${node.inputType.toString(16)} " +
                    "domain=${node.webDomain} " +
                    "htmlTag=${node.htmlInfo?.tag} " +
                    "textLength=$textLength"
        )

        for (i in 0 until node.childCount) {
            dumpNode(node.getChildAt(i), depth + 1)
        }
    }


    private fun extractWebDomain(structure: AssistStructure): String? {
        for (i in 0 until structure.windowNodeCount) {
            traverseForDomain(structure.getWindowNodeAt(i).rootViewNode)?.let { return it }
        }
        return null
    }

    private fun traverseForDomain(node: AssistStructure.ViewNode): String? {
        node.webDomain?.takeIf { it.isNotEmpty() }?.let { return it }
        for (i in 0 until node.childCount) {
            traverseForDomain(node.getChildAt(i))?.let { return it }
        }
        return null
    }

    private fun collectFields(structure: AssistStructure): List<FieldInfo> {
        val candidates = mutableListOf<FieldInfo>()

        for (i in 0 until structure.windowNodeCount) {
            traverseForFields(
                structure.getWindowNodeAt(i).rootViewNode,
                candidates
            )
        }

        val firstPasswordIndex = candidates.indexOfFirst {
            it.kind == FieldKind.PASSWORD
        }

        return candidates.mapIndexedNotNull { index, field ->
            when {
                field.kind != FieldKind.OTHER -> field

                firstPasswordIndex >= 0 &&
                        index < firstPasswordIndex &&
                        field.editable -> field.copy(kind = FieldKind.USERNAME)

                else -> null
            }
        }
    }

    private fun traverseForFields(
        node: AssistStructure.ViewNode,
        out: MutableList<FieldInfo>
    ) {
        node.autofillId?.let { id ->
            if (isFillable(node)) {
                val hints = node.autofillHints?.toList() ?: emptyList()
                out.add(
                    FieldInfo(
                        id = id,
                        kind = classifyField(node, hints),
                        hints = hints,
                        currentValue = node.autofillValue?.textValue?.toString(),
                        editable = true
                    )
                )
            }
        }

        for (i in 0 until node.childCount) {
            traverseForFields(node.getChildAt(i), out)
        }
    }

    private fun isFillable(node: AssistStructure.ViewNode): Boolean {
        if (node.autofillType == View.AUTOFILL_TYPE_TEXT) {
            return true
        }

        val inputClass = node.inputType and InputType.TYPE_MASK_CLASS
        if (
            inputClass == InputType.TYPE_CLASS_TEXT ||
            inputClass == InputType.TYPE_CLASS_NUMBER ||
            inputClass == InputType.TYPE_CLASS_PHONE
        ) {
            return true
        }

        val tag = node.htmlInfo?.tag?.lowercase()
        return tag == "input" || tag == "textarea"
    }

    private fun classifyField(
        node: AssistStructure.ViewNode,
        hints: List<String>
    ): FieldKind {
        for (hint in hints) {
            when (hint) {
                View.AUTOFILL_HINT_PASSWORD ->
                    return FieldKind.PASSWORD

                View.AUTOFILL_HINT_USERNAME,
                View.AUTOFILL_HINT_EMAIL_ADDRESS,
                View.AUTOFILL_HINT_PHONE ->
                    return FieldKind.USERNAME
            }
        }

        val inputClass =
            node.inputType and InputType.TYPE_MASK_CLASS
        val variation =
            node.inputType and InputType.TYPE_MASK_VARIATION

        if (inputClass == InputType.TYPE_CLASS_TEXT) {
            when (variation) {
                InputType.TYPE_TEXT_VARIATION_PASSWORD,
                InputType.TYPE_TEXT_VARIATION_WEB_PASSWORD,
                InputType.TYPE_TEXT_VARIATION_VISIBLE_PASSWORD ->
                    return FieldKind.PASSWORD

                InputType.TYPE_TEXT_VARIATION_EMAIL_ADDRESS,
                InputType.TYPE_TEXT_VARIATION_WEB_EMAIL_ADDRESS,
                InputType.TYPE_TEXT_VARIATION_URI ->
                    return FieldKind.USERNAME
            }
        }

        if (
            inputClass == InputType.TYPE_CLASS_NUMBER &&
            variation == InputType.TYPE_NUMBER_VARIATION_PASSWORD
        ) {
            return FieldKind.PASSWORD
        }

        if (inputClass == InputType.TYPE_CLASS_PHONE) {
            return FieldKind.USERNAME
        }

        val htmlType = htmlAttribute(node, "type")?.lowercase()

        when {
            htmlType?.contains("password") == true ->
                return FieldKind.PASSWORD

            htmlType == "email" ||
                    htmlType == "tel" ||
                    htmlType == "text" ->
                return FieldKind.USERNAME
        }

        val markers = buildString {
            node.idEntry?.let { append(it) }
            append(' ')
            node.hint?.let { append(it) }
            append(' ')
            node.contentDescription
                ?.takeIf { it.isNotEmpty() }
                ?.let { append(it) }
        }.lowercase()

        val passwordMarkers = listOf(
            "password",
            "passwd",
            "пароль",
            "pin",
            "secret"
        )

        val usernameMarkers = listOf(
            "username",
            "user",
            "login",
            "email",
            "e-mail",
            "account",
            "логин",
            "почта",
            "nickname"
        )

        if (passwordMarkers.any(markers::contains)) {
            return FieldKind.PASSWORD
        }

        if (usernameMarkers.any(markers::contains)) {
            return FieldKind.USERNAME
        }

        return FieldKind.OTHER
    }

    @Suppress("SameParameterValue")
    private fun htmlAttribute(
        node: AssistStructure.ViewNode,
        name: String,
    ): String? = node.htmlInfo?.attributes
        ?.firstOrNull { it.first.equals(name, ignoreCase = true) }
        ?.second

    private fun extractSaveData(structure: AssistStructure): SaveData? {
        val fields = mutableListOf<FieldInfo>()
        for (i in 0 until structure.windowNodeCount) {
            traverseForFields(structure.getWindowNodeAt(i).rootViewNode, fields)
        }
        val webDomain = extractWebDomain(structure) ?: ""

        val username = fields.firstOrNull { it.kind == FieldKind.USERNAME }?.currentValue
        val password = fields.firstOrNull { it.kind == FieldKind.PASSWORD }?.currentValue

        return if (username != null || password != null) {
            SaveData(webDomain, username ?: "", password ?: "")
        } else {
            null
        }
    }

    // --- Построение ответов ---

    private fun createFillResponse(
        passwords: List<PasswordEntry>,
        fields: List<FieldInfo>
    ): FillResponse {
        val builder = FillResponse.Builder()

        for ([_, title, _, login, password] in passwords.take(10)) {
            val dataset = Dataset.Builder()

            fields.forEach { field ->
                val value = when (field.kind) {
                    FieldKind.PASSWORD -> AutofillValue.forText(password)
                    FieldKind.USERNAME -> AutofillValue.forText(login)
                    FieldKind.OTHER -> return@forEach
                }
                val menu = createMenuPresentation(title, login)

                if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
                    val presentations = Presentations.Builder()
                        .setMenuPresentation(menu)
                        .build()
                    dataset.setField(
                        field.id,
                        Field.Builder()
                            .setValue(value)
                            .setPresentations(presentations)
                            .build()
                    )
                } else {
                    setValueLegacy(dataset, field.id, value, menu)
                }
            }

            builder.addDataset(dataset.build())
        }

        return builder.build()
    }

    private fun createUnlockResponse(fields: List<FieldInfo>): FillResponse {
        val builder = FillResponse.Builder()

        val intent = Intent(this, MainActivity::class.java).apply {
            flags = Intent.FLAG_ACTIVITY_NEW_TASK
            putExtra("autofill_unlock", true)
        }
        val pendingIntent = PendingIntent.getActivity(
            this, 0, intent,
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
        )

        val menu = createMenuPresentation("Разблокировать SafeBox", "Нажмите для ввода пароля")

        val firstId = fields.first().id
        val ids = fields.map { it.id }.toTypedArray()
        val dataset = Dataset.Builder()

        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
            // API 33+: используем Field с Presentations
            val presentations = Presentations.Builder()
                .setMenuPresentation(menu)
                .build()

            dataset.setField(
                firstId,
                Field.Builder()
                    .setValue(AutofillValue.forText(""))
                    .setPresentations(presentations)
                    .build()
            )
            builder.addDataset(dataset.build())
            builder.setAuthentication(ids, pendingIntent.intentSender, presentations)
        } else {
            // API 30-32: старый API
            setValueLegacy(dataset, firstId, AutofillValue.forText(""), menu)
            builder.addDataset(dataset.build())
            setAuthenticationLegacy(builder, ids, pendingIntent.intentSender, menu)
        }

        return builder.build()
    }

    @Suppress("DEPRECATION")
    private fun setAuthenticationLegacy(
        builder: FillResponse.Builder,
        ids: Array<AutofillId>,
        intentSender: IntentSender?,
        presentation: RemoteViews?
    ) {
        builder.setAuthentication(ids, intentSender, presentation)
    }

    @Suppress("DEPRECATION")
    private fun setValueLegacy(
        dataset: Dataset.Builder,
        id: AutofillId,
        value: AutofillValue,
        presentation: RemoteViews
    ) {
        dataset.setValue(id, value, presentation)
    }

    private fun createMenuPresentation(title: String, subtitle: String): RemoteViews {
        return RemoteViews(packageName, R.layout.autofill_suggestion).apply {
            setTextViewText(R.id.title, title)
            setTextViewText(R.id.subtitle, subtitle)
        }
    }
}

data class SaveData(
    val webDomain: String,
    val username: String,
    val password: String
)