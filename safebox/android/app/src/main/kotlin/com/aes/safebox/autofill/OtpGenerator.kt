package com.aes.safebox.autofill

import java.io.ByteArrayOutputStream
import java.nio.ByteBuffer
import javax.crypto.Mac
import javax.crypto.spec.SecretKeySpec

/**
 * RFC 4226 (HOTP) / RFC 6238 (TOTP). Зеркало OtpCodeGenerator (Dart).
 * Секреты и коды не логируются; при невалидном секрете — null.
 */
object OtpGenerator {

  fun totp(
    secret: String,
    periodSeconds: Int,
    digits: Int,
    algorithm: String,
    nowMs: Long = System.currentTimeMillis(),
  ): String? {
    if (periodSeconds <= 0) return null
    val counter = nowMs / 1000L / periodSeconds
    return hotp(secret, counter, digits, algorithm)
  }

  fun hotp(
    secret: String,
    counter: Long,
    digits: Int,
    algorithm: String,
  ): String? {
    if (counter < 0) return null
    val key = base32Decode(secret) ?: return null
    val len = digits.coerceIn(6, 8)
    return try {
      val macName = when (algorithm.lowercase()) {
        "sha256" -> "HmacSHA256"
        "sha512" -> "HmacSHA512"
        else -> "HmacSHA1"
      }
      val mac = Mac.getInstance(macName)
      mac.init(SecretKeySpec(key, macName))
      val message = ByteBuffer.allocate(8).putLong(counter).array()
      val hash = mac.doFinal(message)
      val offset = hash[hash.size - 1].toInt() and 0x0F
      val binary = ((hash[offset].toInt() and 0x7F) shl 24) or
        ((hash[offset + 1].toInt() and 0xFF) shl 16) or
        ((hash[offset + 2].toInt() and 0xFF) shl 8) or
        (hash[offset + 3].toInt() and 0xFF)
      var mod = 1
      repeat(len) { mod *= 10 }
      (binary % mod).toString().padStart(len, '0')
    } catch (_: Exception) {
      null
    }
  }

  /** RFC 4648 Base32 (A–Z2–7), padding срезается, регистр не важен. */
  private fun base32Decode(input: String): ByteArray? {
    val clean = input.trim().uppercase().trimEnd('=')
    if (clean.isEmpty()) return null
    var buffer = 0
    var bits = 0
    val out = ByteArrayOutputStream()
    for (c in clean) {
      val value = when (c) {
        in 'A'..'Z' -> c - 'A'
        in '2'..'7' -> c - '2' + 26
        else -> return null
      }
      buffer = (buffer shl 5) or value
      bits += 5
      if (bits >= 8) {
        bits -= 8
        out.write((buffer shr bits) and 0xFF)
      }
    }
    val bytes = out.toByteArray()
    return if (bytes.isEmpty()) null else bytes
  }
}
