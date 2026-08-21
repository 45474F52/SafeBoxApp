package com.aes.safebox.autofill

import android.content.Context
import org.json.JSONArray
import org.json.JSONObject
import java.io.File
import java.security.SecureRandom
import javax.crypto.Cipher
import javax.crypto.spec.GCMParameterSpec
import javax.crypto.spec.SecretKeySpec

data class Credential(
    val id: String,
    val url: String?,
    val login: String,
    val password: String,
    val description: String?,
    val tags: List<String>,
    val totpSecret: String?
)

object CredentialRepository {
    fun loadCredentials(
        context: Context,
        masterKey: ByteArray,
        generationId: String
    ): List<Credential> {
        return try {
            // Flutter path_provider getApplicationDocumentsDirectory
            val vaultDir = File(context.filesDir, "SafeBox")
            val file = File(vaultDir, "sbpf.enc")

            if (!file.exists()) return emptyList()

            val rawBase64 = file.readText()
            if (rawBase64.isEmpty()) return emptyList()

            val decryptedBytes = decryptEnvelope(rawBase64, masterKey, generationId)
            val json = String(decryptedBytes, Charsets.UTF_8)

            parseCredentials(json)
        } catch (_: Exception) {
            emptyList()
        }
    }

    fun saveCredential(context: Context, credential: Credential, masterKey: ByteArray, generationId: String) {
        val file = getVaultFile(context)
        val vaultDir = file.parentFile ?: return

        val existing = if (file.exists()) {
            loadCredentials(context, masterKey, generationId).toMutableList()
        } else {
            mutableListOf()
        }

        val existingIndex = existing.indexOfFirst {
            it.url == credential.url && it.login == credential.login
        }
        if (existingIndex >= 0) {
            existing[existingIndex] = credential
        } else {
            existing.add(credential)
        }

        val json = serializeCredentials(existing)

        val encrypted = encryptEnvelope(json.toByteArray(Charsets.UTF_8), masterKey, generationId)

        val bakFile = File(file.parentFile, "${file.name}.bak")
        val tmpFile = File(file.parentFile, "${file.name}.tmp")

        tmpFile.writeBytes(encrypted.toByteArray())

        if (bakFile.exists()) bakFile.delete()
        if (file.exists()) file.renameTo(bakFile)
        tmpFile.renameTo(file)

        try {
            vaultDir.setExecutable(true, false)
            vaultDir.setReadable(false, false)
            vaultDir.setWritable(false, false)
            ProcessBuilder(
                mutableListOf<String>("chmod", "700", vaultDir.absolutePath)
            ).start()
            ProcessBuilder(
                mutableListOf<String>("chmod", "600", file.absolutePath)
            ).start()
        } catch (_: Exception) {}
    }

    private fun getVaultFile(context: Context): File {
        return File(context.filesDir, "SafeBox/sbpf.enc")
    }

    private fun decryptEnvelope(raw: String, key: ByteArray, generationId: String): ByteArray {
        val bytes = android.util.Base64.decode(raw, android.util.Base64.DEFAULT)
        if (bytes.size < 3) throw Exception("Envelope too short")

        val version = bytes[0].toInt()
        val ivLength = bytes[1].toInt()
        if (version != 1) throw Exception("Unknown envelope version: $version")
        if (bytes.size < 2 + ivLength) throw Exception("Envelope truncated")

        val iv = bytes.copyOfRange(2, 2 + ivLength)
        val ciphertext = bytes.copyOfRange(2 + ivLength, bytes.size)

        // 1. Try with actual AAD
        val cipher = Cipher.getInstance("AES/GCM/NoPadding")
        cipher.init(
            Cipher.DECRYPT_MODE,
            SecretKeySpec(key, "AES"),
            GCMParameterSpec(128, iv)
        )
        val aad = "safebox-v1|vault-passwords|$generationId".toByteArray(Charsets.UTF_8)
        cipher.updateAAD(aad)

        return try {
            cipher.doFinal(ciphertext)
        } catch (_: Exception) {
            // 2. Fallback for legacy-format (without generationId)
            val cipherFallback = Cipher.getInstance("AES/GCM/NoPadding")
            cipherFallback.init(
                Cipher.DECRYPT_MODE,
                SecretKeySpec(key, "AES"),
                GCMParameterSpec(128, iv)
            )
            val fallbackAad = "safebox-v1|vault-passwords".toByteArray(Charsets.UTF_8)
            cipherFallback.updateAAD(fallbackAad)

            cipherFallback.doFinal(ciphertext)
        }
    }

    private fun encryptEnvelope(plaintext: ByteArray, key: ByteArray, generationId: String): String {
        val iv = ByteArray(12).also { SecureRandom().nextBytes(it) }

        val cipher = Cipher.getInstance("AES/GCM/NoPadding")
        cipher.init(Cipher.ENCRYPT_MODE, SecretKeySpec(key, "AES"), GCMParameterSpec(128, iv))
        val aad = "safebox-v1|vault-passwords|$generationId".toByteArray(Charsets.UTF_8)
        cipher.updateAAD(aad)

        val ciphertext = cipher.doFinal(plaintext)

        // Format VaultEnvelope v1: [version:1][ivLength:1][iv][ciphertext]
        val envelope = java.io.ByteArrayOutputStream()
        envelope.write(1) // version
        envelope.write(iv.size) // ivLength
        envelope.write(iv)
        envelope.write(ciphertext)

        return android.util.Base64.encodeToString(envelope.toByteArray(), android.util.Base64.NO_WRAP)
    }

    private fun parseCredentials(json: String): List<Credential> {
        val credentials = mutableListOf<Credential>()

        val array = JSONArray(json)
        for (i in 0 until array.length()) {
            val obj = array.getJSONObject(i)
            credentials.add(
                Credential(
                    id = obj.getString("id"),
                    url = obj.optString("url"),
                    login = obj.getString("login"),
                    password = obj.getString("password"),
                    description = obj.optString("description"),
                    tags = if (obj.has("tags")) {
                        val tagsArray = obj.getJSONArray("tags")
                        List(tagsArray.length()) { tagsArray.getString(it) }
                    } else emptyList(),
                    totpSecret = obj.optString("totp")
                )
            )
        }
        return credentials
    }

    private fun serializeCredentials(credentials: List<Credential>): String {
        val array = JSONArray()
        credentials.forEach { cred ->
            val obj = JSONObject().apply {
                put("id", cred.id)
                put("url", cred.url ?: "")
                put("login", cred.login)
                put("password", cred.password)
                put("description", cred.description ?: "")
                put("tags", JSONArray(cred.tags))
                put("totp", cred.totpSecret ?: "")
            }
            array.put(obj)
        }
        return array.toString(2)
    }
}