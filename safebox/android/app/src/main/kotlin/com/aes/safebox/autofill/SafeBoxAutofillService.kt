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

  private enum class FieldKind { USERNAME, PASSWORD, OTP, OTHER }

  private data class FieldInfo(
    val id: AutofillId,
    val kind: FieldKind,
    val hints: List<String>,
    val currentValue: String?,
    val editable: Boolean,
  )

  private lateinit var vaultReader: VaultReader

  override fun onCreate() {
    super.onCreate()
    vaultReader = AutofillBridge.ensure(this)
  }

  override fun onFillRequest(
    request: FillRequest,
    cancellationSignal: CancellationSignal,
    callback: FillCallback,
  ) {
    val structure = request.fillContexts.lastOrNull()?.structure
    if (structure == null) {
      callback.onSuccess(null)
      return
    }
    val webDomain = extractWebDomain(structure)
    val fields = collectFields(structure)
    if (fields.isEmpty()) {
      callback.onSuccess(null)
      return
    }
    cancellationSignal.setOnCancelListener { }
    val otpFields = fields.filter { it.kind == FieldKind.OTP }
    val credFields = fields.filter { it.kind != FieldKind.OTP }
    Thread {
      try {
        // OTP-поля: коды из разблокированного vault, иначе unlock-датасет.
        if (otpFields.isNotEmpty()) {
          if (!vaultReader.isUnlocked()) {
            callback.onSuccess(createUnlockResponse(fields))
            return@Thread
          }
          val otps = matchedOtpEntries(webDomain)
          if (otps.isNotEmpty()) {
            callback.onSuccess(createOtpResponse(otps, otpFields))
            return@Thread
          }
          if (credFields.isEmpty()) {
            callback.onSuccess(null)
            return@Thread
          }
        }
        if (credFields.isEmpty()) {
          callback.onSuccess(null)
          return@Thread
        }
        val passwords = if (webDomain != null) {
          vaultReader.getPasswordsForDomain(webDomain)
        } else {
          vaultReader.getAllPasswords()
        }
        val host = sanitizeHost(webDomain)
        when {
          passwords.isNotEmpty() -> callback.onSuccess(createFillResponse(passwords, credFields))

          !vaultReader.isUnlocked() -> {
            callback.onSuccess(createUnlockResponse(credFields))
            if (host != null) AutofillBridge.onVaultLocked(this, host)
          }

          else -> {
            // FillCallback однократный: закрываем сразу,
            // удалённый поиск идёт фоном, результат — в локальный vault.
            callback.onSuccess(null)
            if (host != null) AutofillBridge.onLocalMiss(this, host)
          }
        }
      } catch (_: Exception) {
        callback.onFailure("Autofill failed")
      }
    }.start()
  }

  override fun onSaveRequest(request: SaveRequest, callback: SaveCallback) {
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

  /// Только host: без схемы, credentials, порта, path/query.
  private fun sanitizeHost(raw: String?): String? {
    var value = raw?.trim()?.lowercase() ?: return null
    if (value.isEmpty() || value.length > 2048) return null
    value = value.substringAfter("://", value)
    value = value.substringBefore('/').substringBefore('?').substringBefore('#')
    value = value.substringAfterLast('@')
    value = value.substringBefore(':')
    if (value.startsWith("www.")) value = value.substring(4)
    if (value.isEmpty() || value.length > 253) return null
    if (!value.all { it in 'a'..'z' || it in '0'..'9' || it == '.' || it == '-' }) {
      return null
    }
    if (value.startsWith(".") || value.endsWith(".") || value.contains("..")) {
      return null
    }
    return value
  }

  // --- Обход дерева ---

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
      traverseForFields(structure.getWindowNodeAt(i).rootViewNode, candidates)
    }
    val firstPasswordIndex = candidates.indexOfFirst { it.kind == FieldKind.PASSWORD }
    return candidates.mapIndexedNotNull { index, field ->
      when {
        field.kind == FieldKind.OTP -> field
        field.kind != FieldKind.OTHER -> field
        firstPasswordIndex >= 0 && index < firstPasswordIndex && field.editable -> field.copy(kind = FieldKind.USERNAME)

        else -> null
      }
    }
  }

  private fun traverseForFields(
    node: AssistStructure.ViewNode,
    out: MutableList<FieldInfo>,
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
            editable = true,
          ),
        )
      }
    }
    for (i in 0 until node.childCount) {
      traverseForFields(node.getChildAt(i), out)
    }
  }

  private fun isFillable(node: AssistStructure.ViewNode): Boolean {
    if (node.autofillType == View.AUTOFILL_TYPE_TEXT) return true
    val inputClass = node.inputType and InputType.TYPE_MASK_CLASS
    if (inputClass == InputType.TYPE_CLASS_TEXT || inputClass == InputType.TYPE_CLASS_NUMBER || inputClass == InputType.TYPE_CLASS_PHONE) {
      return true
    }
    val tag = node.htmlInfo?.tag?.lowercase()
    return tag == "input" || tag == "textarea"
  }

  private fun classifyField(
    node: AssistStructure.ViewNode,
    hints: List<String>,
  ): FieldKind {
    // OTP — раньше password/username: поле кода не должно стать «паролем».
    for (hint in hints) {
      val h = hint.lowercase()
      if (h == HINT_SMS_OTP || h.contains("otp") || h.contains("onetimecode") || h.contains("totp") || h.contains(
          "2fa"
        )
      ) {
        return FieldKind.OTP
      }
    }
    val markers = buildString {
      node.idEntry?.let { append(it) }
      append(' ')
      node.hint?.let { append(it) }
      append(' ')
      node.contentDescription?.takeIf { it.isNotEmpty() }?.let { append(it) }
    }.lowercase()
    val otpMarkers = listOf(
      "otp", "totp", "2fa", "one_time", "onetime", "one-time", "one time",
      "verification_code", "verificationcode", "verification code",
      "код подтверждения", "одноразов", "код 2fa", "sms_code", "sms code",
    )
    if (otpMarkers.any(markers::contains)) return FieldKind.OTP
    for (hint in hints) {
      when (hint) {
        View.AUTOFILL_HINT_PASSWORD -> return FieldKind.PASSWORD
        View.AUTOFILL_HINT_USERNAME, View.AUTOFILL_HINT_EMAIL_ADDRESS, View.AUTOFILL_HINT_PHONE -> return FieldKind.USERNAME
      }
    }
    val inputClass = node.inputType and InputType.TYPE_MASK_CLASS
    val variation = node.inputType and InputType.TYPE_MASK_VARIATION
    if (inputClass == InputType.TYPE_CLASS_TEXT) {
      when (variation) {
        InputType.TYPE_TEXT_VARIATION_PASSWORD, InputType.TYPE_TEXT_VARIATION_WEB_PASSWORD, InputType.TYPE_TEXT_VARIATION_VISIBLE_PASSWORD -> return FieldKind.PASSWORD

        InputType.TYPE_TEXT_VARIATION_EMAIL_ADDRESS, InputType.TYPE_TEXT_VARIATION_WEB_EMAIL_ADDRESS, InputType.TYPE_TEXT_VARIATION_URI -> return FieldKind.USERNAME
      }
    }
    if (inputClass == InputType.TYPE_CLASS_NUMBER && variation == InputType.TYPE_NUMBER_VARIATION_PASSWORD) {
      return FieldKind.PASSWORD
    }
    if (inputClass == InputType.TYPE_CLASS_PHONE) return FieldKind.USERNAME
    val htmlType = htmlAttribute(node, "type")?.lowercase()
    when {
      htmlType?.contains("password") == true -> return FieldKind.PASSWORD
      htmlType == "email" || htmlType == "tel" || htmlType == "text" -> return FieldKind.USERNAME
    }
    val passwordMarkers = listOf("password", "passwd", "пароль", "pin", "secret")
    val usernameMarkers = listOf(
      "username", "user", "login", "email", "e-mail",
      "account", "логин", "почта", "nickname",
    )
    if (passwordMarkers.any(markers::contains)) return FieldKind.PASSWORD
    if (usernameMarkers.any(markers::contains)) return FieldKind.USERNAME
    return FieldKind.OTHER
  }

  @Suppress("SameParameterValue")
  private fun htmlAttribute(
    node: AssistStructure.ViewNode,
    name: String,
  ): String? =
    node.htmlInfo?.attributes?.firstOrNull { it.first.equals(name, ignoreCase = true) }?.second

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

  // --- OTP ---

  /** Матч issuer ↔ host/package; без совпадений — все записи (лимит в ответе). */
  private fun matchedOtpEntries(webDomain: String?): List<OtpEntry> {
    val all = vaultReader.getOtpEntries()
    if (all.isEmpty()) return emptyList()
    val hostRoot =
      sanitizeHost(webDomain)?.substringBefore('.')?.filter { it.isLetterOrDigit() }?.lowercase()
        ?: ""
    val pkgTokens = packageName.lowercase().split('.', '_', '-')
      .filter { it.length >= 4 && it !in PKG_STOP_WORDS }
    val matched = all.filter { entry ->
      val issuer = entry.issuer.lowercase().filter { it.isLetterOrDigit() }
      if (issuer.isEmpty()) return@filter false
      if (hostRoot.isNotEmpty() && (issuer.contains(hostRoot) || hostRoot.contains(issuer))) {
        return@filter true
      }
      pkgTokens.any { issuer.contains(it) || it.contains(issuer) }
    }
    return matched.ifEmpty { all }
  }

  private fun createOtpResponse(
    entries: List<OtpEntry>,
    otpFields: List<FieldInfo>,
  ): FillResponse? {
    val builder = FillResponse.Builder()
    var added = 0
    for (entry in entries.take(10)) {
      val code = if (entry.type == "hotp") {
        OtpGenerator.hotp(entry.secret, entry.counter, entry.digits, entry.algorithm)
      } else {
        OtpGenerator.totp(entry.secret, entry.periodSeconds, entry.digits, entry.algorithm)
      } ?: continue
      val name = entry.displayName()
      val menu = createMenuPresentation(
        name,
        getString(R.string.autofillOtpSubtitle, entry.account.ifEmpty { name }),
      )
      val dataset = Dataset.Builder()
      for ((id) in otpFields) {
        val value = AutofillValue.forText(code)
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
          val presentations = Presentations.Builder().setMenuPresentation(menu).build()
          dataset.setField(
            id,
            Field.Builder().setValue(value).setPresentations(presentations).build(),
          )
        } else {
          setValueLegacy(dataset, id, value, menu)
        }
      }
      builder.addDataset(dataset.build())
      added++
    }
    return if (added > 0) builder.build() else null
  }

  // --- Построение ответов ---

  private fun createFillResponse(
    passwords: List<PasswordEntry>,
    fields: List<FieldInfo>,
  ): FillResponse {
    val builder = FillResponse.Builder()
    for ([_, title, _, login, password] in passwords.take(10)) {
      val dataset = Dataset.Builder()
      fields.forEach { field ->
        val value = when (field.kind) {
          FieldKind.PASSWORD -> AutofillValue.forText(password)
          FieldKind.USERNAME -> AutofillValue.forText(login)
          else -> return@forEach
        }
        val menu = createMenuPresentation(title, login)
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
          val presentations = Presentations.Builder().setMenuPresentation(menu).build()
          dataset.setField(
            field.id,
            Field.Builder().setValue(value).setPresentations(presentations).build(),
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
      PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
    )
    val menu = createMenuPresentation(
      getString(R.string.autofillUnlockTitle),
      getString(R.string.autofillUnlockSubtitle),
    )
    val firstId = fields.first().id
    val ids = fields.map { it.id }.toTypedArray()
    val dataset = Dataset.Builder()
    if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
      val presentations = Presentations.Builder().setMenuPresentation(menu).build()
      dataset.setField(
        firstId,
        Field.Builder().setValue(AutofillValue.forText("")).setPresentations(presentations).build(),
      )
      builder.addDataset(dataset.build())
      builder.setAuthentication(ids, pendingIntent.intentSender, presentations)
    } else {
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
    presentation: RemoteViews?,
  ) {
    builder.setAuthentication(ids, intentSender, presentation)
  }

  @Suppress("DEPRECATION")
  private fun setValueLegacy(
    dataset: Dataset.Builder,
    id: AutofillId,
    value: AutofillValue,
    presentation: RemoteViews,
  ) {
    dataset.setValue(id, value, presentation)
  }

  private fun createMenuPresentation(title: String, subtitle: String): RemoteViews {
    return RemoteViews(packageName, R.layout.autofill_suggestion).apply {
      setTextViewText(R.id.title, title)
      setTextViewText(R.id.subtitle, subtitle)
    }
  }

  private companion object {
    const val HINT_SMS_OTP = "smsotpcode"

    val PKG_STOP_WORDS = setOf(
      "android", "safebox", "mobile", "client", "application",
    )
  }
}

data class SaveData(
  val webDomain: String,
  val username: String,
  val password: String,
)
