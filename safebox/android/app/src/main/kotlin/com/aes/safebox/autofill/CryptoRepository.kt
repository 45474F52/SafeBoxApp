package com.aes.safebox.autofill

import android.content.Context
import android.security.keystore.KeyGenParameterSpec
import android.security.keystore.KeyProperties
import androidx.core.content.edit
import java.security.KeyStore
import javax.crypto.Cipher
import javax.crypto.KeyGenerator
import javax.crypto.SecretKey
import javax.crypto.spec.GCMParameterSpec

object CryptoRepository {
    private const val KEYSTORE_ALIAS = "sb_master_key"
    private const val PREFS_NAME = "sb_autofill_prefs"
    private const val KEY_ENCRYPTED_MASTER = "encrypted_master_key"
    private const val KEY_IV = "master_key_iv"
    private const val KEY_GENERATION_ID = "vault_generation_id"
    private const val KEY_LAST_ACCESS = "last_access_time"
    private const val TIMEOUT_MS = 15 * 60 * 1000L // 15 minutes

    private var masterKey: ByteArray? = null
    private var generationId: String? = null
    private lateinit var prefs: android.content.SharedPreferences

    fun init(context: Context) {
        prefs = context.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
        generationId = prefs.getString(KEY_GENERATION_ID, null)
    }

    fun saveMasterKey(key: ByteArray, genId: String) {
        val keystoreKey = getOrCreateKeystoreKey()
        val cipher = Cipher.getInstance("AES/GCM/NoPadding")
        cipher.init(Cipher.ENCRYPT_MODE, keystoreKey)

        prefs.edit {
            putString(
                KEY_ENCRYPTED_MASTER,
                android.util.Base64.encodeToString(
                    cipher.doFinal(key),
                    android.util.Base64.NO_WRAP))
            putString(
                KEY_IV,
                android.util.Base64.encodeToString(
                    cipher.iv,
                    android.util.Base64.NO_WRAP))
            putString(
                KEY_GENERATION_ID,
                genId)
            putLong(
                KEY_LAST_ACCESS,
                System.currentTimeMillis())
        }
        masterKey = key
        generationId = genId
    }

    fun getMasterKey(): ByteArray? {
        val lastAccess = prefs.getLong(KEY_LAST_ACCESS, 0)
        if (System.currentTimeMillis() - lastAccess > TIMEOUT_MS) {
            masterKey = null
            return null
        }

        masterKey?.let {
            prefs.edit { putLong(KEY_LAST_ACCESS, System.currentTimeMillis()) }
            return it
        }

        return try {
            val encrypted = prefs.getString(KEY_ENCRYPTED_MASTER, null) ?: return null
            val iv = prefs.getString(KEY_IV, null) ?: return null
            generationId = prefs.getString(KEY_GENERATION_ID, null)

            val keystoreKey = getOrCreateKeystoreKey()
            val cipher = Cipher.getInstance("AES/GCM/NoPadding")
            cipher.init(Cipher.DECRYPT_MODE, keystoreKey, GCMParameterSpec(
                128,
                android.util.Base64.decode(iv, android.util.Base64.NO_WRAP))
            )

            val decrypted = cipher.doFinal(android.util.Base64.decode(
                encrypted,
                android.util.Base64.NO_WRAP
            ))

            masterKey = decrypted
            prefs.edit { putLong(KEY_LAST_ACCESS, System.currentTimeMillis()) }
            decrypted
        } catch (_: Exception) {
            null
        }
    }

    fun getGenerationId(): String? = generationId

    fun clearMasterKey() {
        masterKey?.fill(0)
        masterKey = null
        prefs.edit {
            remove(KEY_ENCRYPTED_MASTER)
            remove(KEY_IV)
            remove(KEY_LAST_ACCESS)
        }
    }

    private fun getOrCreateKeystoreKey(): SecretKey {
        val keyStore = KeyStore.getInstance("AndroidKeyStore").apply { load(null) }
        if (keyStore.containsAlias(KEYSTORE_ALIAS)) {
            val entry = keyStore.getEntry(KEYSTORE_ALIAS, null)
            return (entry as KeyStore.SecretKeyEntry).secretKey
        }

        val keyGenerator = KeyGenerator.getInstance(
            KeyProperties.KEY_ALGORITHM_AES,
            "AndroidKeyStore"
        )

        val spec = KeyGenParameterSpec.Builder(
            KEYSTORE_ALIAS,
            KeyProperties.PURPOSE_ENCRYPT or KeyProperties.PURPOSE_DECRYPT
        )
            .setBlockModes(KeyProperties.BLOCK_MODE_GCM)
            .setEncryptionPaddings(KeyProperties.ENCRYPTION_PADDING_NONE)
            .setKeySize(256)
            .setUserAuthenticationRequired(true)
            .setUserAuthenticationParameters(
                30,
                KeyProperties.AUTH_BIOMETRIC_STRONG
                        or KeyProperties.AUTH_DEVICE_CREDENTIAL
            )
            .build()

        keyGenerator.init(spec)
        return keyGenerator.generateKey()
    }
}