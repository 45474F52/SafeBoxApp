package com.aes.safebox.autofill

import android.util.Base64
import javax.crypto.Cipher
import javax.crypto.SecretKey
import javax.crypto.spec.GCMParameterSpec
import javax.crypto.spec.SecretKeySpec

class VaultCrypto {

    companion object {
        private const val GCM_TAG_LENGTH_BITS = 128
        private const val AES_GCM = "AES/GCM/NoPadding"
    }

    fun decrypt(ciphertext: String, key: ByteArray, purpose: String): String {
        try {
            val envelope = VaultEnvelope.decode(ciphertext)

            val cipher = Cipher.getInstance(AES_GCM)
            val secretKey: SecretKey = SecretKeySpec(key, "AES")
            val spec = GCMParameterSpec(GCM_TAG_LENGTH_BITS, envelope.iv)
            cipher.init(Cipher.DECRYPT_MODE, secretKey, spec)
            cipher.updateAAD(purpose.toByteArray(Charsets.UTF_8))

            val plaintext = cipher.doFinal(envelope.ciphertext)
            return String(plaintext, Charsets.UTF_8)
        } catch (e: Exception) {
            throw VaultException("Decryption failed", e)
        }
    }
}

class VaultEnvelope(
    val version: Int,
    val iv: ByteArray,
    val ciphertext: ByteArray
) {
    companion object {
        private const val CURRENT_VERSION = 1

        fun decode(raw: String): VaultEnvelope {
            val bytes = try {
                Base64.decode(raw.trim(), Base64.DEFAULT)
            } catch (e: Exception) {
                throw VaultException("Invalid envelope base64", e)
            }

            if (bytes.size < 3) {
                throw VaultException("Envelope too short")
            }

            val version = bytes[0].toInt() and 0xFF
            if (version != CURRENT_VERSION) {
                throw VaultException("Unknown envelope version: $version")
            }

            val ivLength = bytes[1].toInt() and 0xFF
            if (ivLength == 0 || bytes.size < 2 + ivLength) {
                throw VaultException("Envelope truncated")
            }

            val iv = bytes.copyOfRange(2, 2 + ivLength)
            val ciphertext = bytes.copyOfRange(2 + ivLength, bytes.size)

            return VaultEnvelope(version, iv, ciphertext)
        }
    }
}

class VaultException(message: String, cause: Throwable? = null) : Exception(message, cause)