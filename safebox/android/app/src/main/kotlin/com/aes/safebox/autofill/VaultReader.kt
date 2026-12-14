package com.aes.safebox.autofill

import android.content.SharedPreferences
import androidx.core.net.toUri
import org.json.JSONArray
import org.json.JSONObject
import java.io.File
import java.security.KeyStore
import javax.crypto.Cipher
import javax.crypto.SecretKey
import javax.crypto.spec.GCMParameterSpec
import androidx.core.content.edit

class VaultReader(private val prefs: SharedPreferences) {

    private val crypto = VaultCrypto()
    private var cachedPasswords: List<PasswordEntry>? = null
    private var cachedVaultKey: ByteArray? = null

    fun isUnlocked(): Boolean =
        cachedVaultKey != null || readKeyFromDisk() != null

    fun getPasswordsForDomain(domain: String): List<PasswordEntry> {
        val passwords = cachedPasswords ?: loadAllPasswords() ?: return emptyList()
        return passwords.filter { matchesDomain(it.url, domain) }
    }

    fun invalidateCache() {
        cachedPasswords = null
    }

    fun storeVaultKey(key: ByteArray, vaultDir: String) {
        cachedVaultKey?.fill(0)
        cachedVaultKey = key.copyOf()
        cachedPasswords = null
        prefs.edit { putString(KEY_DIR, vaultDir) }
        saveKeyToDisk(key)
    }

    fun clearVaultKey() {
        cachedVaultKey?.fill(0)
        cachedVaultKey = null
        cachedPasswords = null
        deleteKeyFromDisk()
    }

    fun getAllPasswords(): List<PasswordEntry> =
        cachedPasswords ?: loadAllPasswords() ?: emptyList()

    private fun loadAllPasswords(): List<PasswordEntry>? {
        val key = cachedVaultKey ?: readKeyFromDisk() ?: run {
            AutofillBridge.requestUnlock()
            return null
        }
        cachedVaultKey = key

        val dir = prefs.getString(KEY_DIR, null) ?: run {
            AutofillBridge.requestUnlock()
            return null
        }

        val file = File(dir, FILE_PASSWORDS)
        if (!file.exists()) return emptyList()

        return try {
            val plaintext = crypto.decrypt(file.readText(), key, PURPOSE_PASSWORDS)
            val passwords = parseItems(plaintext).mapNotNull(::toEntry)
            cachedPasswords = passwords
            passwords
        } catch (_: Exception) {
            clearVaultKey()
            null
        }
    }

    private fun parseItems(plaintext: String): List<JSONObject> {
        val trimmed = plaintext.trimStart()
        if (trimmed.startsWith("[")) {
            val arr = JSONArray(trimmed)
            return (0 until arr.length()).map { arr.getJSONObject(it) }
        }
        val obj = JSONObject(trimmed)
        val arr = obj.optJSONArray("items") ?: obj.optJSONArray("data") ?: JSONArray()
        return (0 until arr.length()).map { arr.getJSONObject(it) }
    }

    private fun toEntry(item: JSONObject): PasswordEntry? {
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
    }
}

data class PasswordEntry(
    val id: String,
    val title: String,
    val url: String,
    val login: String,
    val password: String,
)