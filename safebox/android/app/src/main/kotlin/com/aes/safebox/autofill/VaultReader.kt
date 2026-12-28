package com.aes.safebox.autofill

import android.content.SharedPreferences
import androidx.core.content.edit
import androidx.core.net.toUri
import org.json.JSONObject
import java.io.ByteArrayInputStream
import java.io.File
import java.security.KeyStore
import java.util.zip.GZIPInputStream
import javax.crypto.Cipher
import javax.crypto.SecretKey
import javax.crypto.spec.GCMParameterSpec

class VaultReader(private val prefs: SharedPreferences) {

  private val crypto = VaultCrypto()
  private var cachedPasswords: List<PasswordEntry>? = null
  private var cachedPasswordsSignature: String? = null
  private var cachedOtp: List<OtpEntry>? = null
  private var cachedOtpSignature: String? = null
  private var cachedVaultKey: ByteArray? = null

  fun isUnlocked(): Boolean =
    cachedVaultKey != null || readKeyFromDisk() != null

  fun getPasswordsForDomain(domain: String): List<PasswordEntry> {
    val passwords = passwordsSnapshot() ?: return emptyList()
    return passwords.filter { matchesDomain(it.url, domain) }
  }

  fun getAllPasswords(): List<PasswordEntry> =
    passwordsSnapshot() ?: emptyList()

  /** Все неудалённые OTP-записи (TOTP + HOTP). Locked/сбой чтения — []. */
  fun getOtpEntries(): List<OtpEntry> = otpSnapshot() ?: emptyList()

  fun invalidateCache() {
    cachedPasswords = null
    cachedPasswordsSignature = null
    cachedOtp = null
    cachedOtpSignature = null
  }

  fun storeVaultKey(key: ByteArray, vaultDir: String) {
    cachedVaultKey?.fill(0)
    cachedVaultKey = key.copyOf()
    invalidateCache()
    prefs.edit { putString(KEY_DIR, vaultDir) }
    saveKeyToDisk(key)
  }

  fun clearVaultKey() {
    cachedVaultKey?.fill(0)
    cachedVaultKey = null
    invalidateCache()
    deleteKeyFromDisk()
  }

  /// Само-healing кэш по сигнатуре файла. Ошибка чтения/расшифровки НЕ
  /// означает lock: ключ не стираем, сессия жива во Flutter, следующий
  /// запрос перечитает файл. Locked определяется только наличием ключа.
  private fun passwordsSnapshot(): List<PasswordEntry>? {
    val dir = prefs.getString(KEY_DIR, null) ?: return null
    val file = File(dir, FILE_PASSWORDS)
    val signature = fileSignature(file)
    if (cachedPasswords != null && cachedPasswordsSignature == signature) {
      return cachedPasswords
    }
    val key = cachedVaultKey ?: readKeyFromDisk() ?: run {
      AutofillBridge.requestUnlock()
      return null
    }
    cachedVaultKey = key
    if (!file.exists()) {
      cachedPasswords = emptyList()
      cachedPasswordsSignature = signature
      return cachedPasswords
    }
    // current → bak, как EncryptedFileStorage.readEntries.
    val entries = readContainer(file, key, PURPOSE_PASSWORDS, ::toPasswordEntry)
      ?: readContainer(File(file.path + ".bak"), key, PURPOSE_PASSWORDS, ::toPasswordEntry)
      ?: return null
    cachedPasswords = entries
    cachedPasswordsSignature = signature
    return entries
  }

  private fun otpSnapshot(): List<OtpEntry>? {
    val dir = prefs.getString(KEY_DIR, null) ?: return null
    val file = File(dir, FILE_OTP)
    val signature = fileSignature(file)
    if (cachedOtp != null && cachedOtpSignature == signature) {
      return cachedOtp
    }
    val key = cachedVaultKey ?: readKeyFromDisk() ?: return null
    cachedVaultKey = key
    if (!file.exists()) {
      cachedOtp = emptyList()
      cachedOtpSignature = signature
      return cachedOtp
    }
    val entries = readContainer(file, key, PURPOSE_OTP, ::toOtpEntry)
      ?: readContainer(File(file.path + ".bak"), key, PURPOSE_OTP, ::toOtpEntry)
      ?: return null
    cachedOtp = entries
    cachedOtpSignature = signature
    return entries
  }

  /// SBFR-контейнер: manifest + per-entry frames (AES-GCM, AAD=purpose),
  /// каждый frame — gzip(JSON одной записи). Зеркало EncryptedFileStorage.
  private fun <T> readContainer(
    file: File,
    key: ByteArray,
    purpose: String,
    toEntry: (JSONObject) -> T?,
  ): List<T>? {
    return try {
      if (!file.exists()) return null
      val bytes = file.readBytes()
      if (bytes.isEmpty()) return emptyList()
      val parsed = VaultContainer.parse(bytes)
      val manifest = JSONObject(crypto.decrypt(parsed.manifest, key, purpose))
      if (manifest.optInt("v") != VaultContainer.VERSION) return null
      if (manifest.optInt("count") != parsed.frames.size) return null
      val hashes = parsed.frames.map { VaultContainer.frameHash(it.id, it.payload) }
      if (VaultContainer.rootHash(hashes) != manifest.optString("root")) return null
      val entries = ArrayList<T>(parsed.frames.size)
      for ([_, payload] in parsed.frames) {
        val json = gunzip(crypto.decryptBytes(payload, key, purpose))
        toEntry(JSONObject(json))?.let(entries::add)
      }
      entries
    } catch (_: Exception) {
      null
    }
  }

  private fun gunzip(bytes: ByteArray): String =
    GZIPInputStream(ByteArrayInputStream(bytes)).use { input ->
      String(input.readBytes(), Charsets.UTF_8)
    }

  private fun fileSignature(file: File): String? = try {
    if (!file.exists()) null else "${file.length()}|${file.lastModified()}"
  } catch (_: Exception) {
    null
  }

  private fun toPasswordEntry(item: JSONObject): PasswordEntry? {
    if (!item.isNull("deletedAt") && item.optString("deletedAt").isNotEmpty()) return null
    val password = unwrapSensitive(item.opt("password")) ?: return null
    val id = item.optString("id").ifEmpty { return null }
    return PasswordEntry(
      id = id,
      title = item.optString("title", ""),
      url = item.optString("url", ""),
      login = item.optString("login", ""),
      password = password,
    )
  }

  private fun toOtpEntry(item: JSONObject): OtpEntry? {
    if (!item.isNull("deletedAt") && item.optString("deletedAt").isNotEmpty()) return null
    val secret = unwrapSensitive(item.opt("secret")) ?: return null
    val id = item.optString("id").ifEmpty { return null }
    return OtpEntry(
      id = id,
      issuer = item.optString("issuer", ""),
      account = item.optString("account", ""),
      secret = secret,
      type = item.optString("type", "totp"),
      algorithm = item.optString("algorithm", "sha1"),
      digits = item.optInt("digits", 6),
      periodSeconds = item.optInt("periodSeconds", 30),
      counter = item.optLong("counter", 0L),
    )
  }

  private fun unwrapSensitive(raw: Any?): String? = when (raw) {
    is String -> raw
    is JSONObject -> raw.optString("value").ifEmpty { null }
    else -> null
  }

  private fun matchesDomain(itemUrl: String, requestDomain: String): Boolean {
    val itemHost = extractHost(itemUrl) ?: return false
    val reqHost = extractHost(requestDomain) ?: return false
    return itemHost == reqHost ||
      itemHost.removePrefix("www.") == reqHost.removePrefix("www.") ||
      reqHost.endsWith(".${itemHost.removePrefix("www.")}") ||
      itemHost.endsWith(".${reqHost.removePrefix("www.")}")
  }

  private fun extractHost(url: String): String? = try {
    val s = url.trim()
    if (s.isEmpty()) return null
    val uri = if (s.contains("://")) s.toUri() else "https://$s".toUri()
    uri.host?.lowercase()?.removePrefix("www.")
  } catch (_: Exception) {
    null
  }

  // --- ключ: Keystore-шифрование, материал в файле внутри vaultDir ---

  private fun keyFile(): File? =
    prefs.getString(KEY_DIR, null)?.let { File(it, FILE_KEY) }

  private fun saveKeyToDisk(key: ByteArray) {
    val file = keyFile() ?: return
    try {
      val secret = getOrCreateKeystoreKey() ?: return
      val cipher = Cipher.getInstance(TRANSFORM)
      cipher.init(Cipher.ENCRYPT_MODE, secret)
      val enc = cipher.doFinal(key)
      // iv(12) + ciphertext+tag
      val blob = cipher.iv + enc
      file.writeBytes(blob)
    } catch (_: Exception) {
      // Keystore недоступен — ключ только в RAM
    }
  }

  private fun readKeyFromDisk(): ByteArray? {
    val file = keyFile() ?: return null
    return try {
      val blob = file.readBytes()
      if (blob.size <= IV_LEN) return null
      val iv = blob.copyOfRange(0, IV_LEN)
      val enc = blob.copyOfRange(IV_LEN, blob.size)
      val secret = getOrCreateKeystoreKey() ?: return null
      val cipher = Cipher.getInstance(TRANSFORM)
      cipher.init(Cipher.DECRYPT_MODE, secret, GCMParameterSpec(TAG_BITS, iv))
      cipher.doFinal(enc)
    } catch (_: Exception) {
      null
    }
  }

  private fun deleteKeyFromDisk() {
    try {
      keyFile()?.delete()
      val ks = KeyStore.getInstance("AndroidKeyStore").apply { load(null) }
      if (ks.containsAlias(ALIAS)) ks.deleteEntry(ALIAS)
    } catch (_: Exception) {
    }
  }

  private fun getOrCreateKeystoreKey(): SecretKey? {
    val ks = KeyStore.getInstance("AndroidKeyStore").apply { load(null) }
    (ks.getKey(ALIAS, null) as? SecretKey)?.let { return it }
    val generator = javax.crypto.KeyGenerator.getInstance("AES", "AndroidKeyStore")
    generator.init(
      android.security.keystore.KeyGenParameterSpec.Builder(
        ALIAS,
        android.security.keystore.KeyProperties.PURPOSE_ENCRYPT or
          android.security.keystore.KeyProperties.PURPOSE_DECRYPT,
      )
        .setKeySize(256)
        .setBlockModes(android.security.keystore.KeyProperties.BLOCK_MODE_GCM)
        .setEncryptionPaddings(android.security.keystore.KeyProperties.ENCRYPTION_PADDING_NONE)
        .build(),
    )
    return generator.generateKey()
  }

  private companion object {
    const val ALIAS = "safebox_autofill_key"
    const val TRANSFORM = "AES/GCM/NoPadding"
    const val TAG_BITS = 128
    const val IV_LEN = 12
    const val KEY_DIR = "vault_dir"
    const val FILE_KEY = "autofill_key.bin"
    const val FILE_PASSWORDS = "vault-passwords.enc"
    const val PURPOSE_PASSWORDS = "vault-passwords"
    const val FILE_OTP = "vault-otp.enc"
    const val PURPOSE_OTP = "vault-otp"
  }
}

data class PasswordEntry(
  val id: String,
  val title: String,
  val url: String,
  val login: String,
  val password: String,
)

data class OtpEntry(
  val id: String,
  val issuer: String,
  val account: String,
  val secret: String,
  val type: String,
  val algorithm: String,
  val digits: Int,
  val periodSeconds: Int,
  val counter: Long,
) {
  fun displayName(): String = issuer.ifEmpty { account }.ifEmpty { id }
}
