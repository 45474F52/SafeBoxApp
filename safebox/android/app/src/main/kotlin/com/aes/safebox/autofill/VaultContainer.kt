package com.aes.safebox.autofill

import java.security.MessageDigest

/**
 * Зеркало lib/data/storage/vault_container.dart (SBFR v1).
 * Layout: 'SBFR' | ver u8 | count u32le |
 *   count × (idLen u32le | idUtf8 | payloadLen u32le | payloadAscii) |
 *   manifestLen u32le | manifestAscii.
 * payload/manifest — base64-конверты VaultCipher (AAD = purpose).
 */
internal object VaultContainer {
  const val VERSION = 1
  private val MAGIC = byteArrayOf(0x53, 0x42, 0x46, 0x52) // SBFR
  private const val MAX_FRAMES = 1 shl 20
  private const val MAX_ID_BYTES = 4096

  data class Frame(val id: String, val payload: String)
  data class Parsed(val frames: List<Frame>, val manifest: String)

  fun parse(bytes: ByteArray): Parsed {
    if (bytes.size < 9) throw VaultException("container too short")
    for (i in MAGIC.indices) {
      if (bytes[i] != MAGIC[i]) throw VaultException("container magic mismatch")
    }
    var offset = 4
    if ((bytes[offset++].toInt() and 0xFF) != VERSION) {
      throw VaultException("container version unsupported")
    }
    val count = readU32(bytes, offset)
    offset += 4
    if (count !in 0..MAX_FRAMES) {
      throw VaultException("container frame count invalid")
    }
    val frames = ArrayList<Frame>(minOf(count, 4096))
    repeat(count) {
      val idLen = readU32(bytes, offset)
      offset += 4
      if (idLen !in 1..MAX_ID_BYTES) {
        throw VaultException("container id length invalid")
      }
      val id = readString(bytes, offset, idLen, Charsets.UTF_8)
      offset += idLen
      val payloadLen = readU32(bytes, offset)
      offset += 4
      if (payloadLen < 0) throw VaultException("container payload length invalid")
      val payload = readString(bytes, offset, payloadLen, Charsets.US_ASCII)
      offset += payloadLen
      frames.add(Frame(id, payload))
    }
    val manifestLen = readU32(bytes, offset)
    offset += 4
    if (manifestLen < 0) throw VaultException("container manifest length invalid")
    val manifest = readString(bytes, offset, manifestLen, Charsets.US_ASCII)
    offset += manifestLen
    if (offset != bytes.size) throw VaultException("container trailing bytes")
    return Parsed(frames, manifest)
  }

  /** SHA-256(idUtf8 + payloadAsciiBytes) — как VaultContainer.frameHash. */
  fun frameHash(id: String, payload: String): ByteArray {
    val digest = MessageDigest.getInstance("SHA-256")
    digest.update(id.toByteArray(Charsets.UTF_8))
    digest.update(payload.toByteArray(Charsets.US_ASCII))
    return digest.digest()
  }

  /** SHA-256 над конкатенацией frame-хешей в порядке файла, lowercase hex. */
  fun rootHash(hashes: List<ByteArray>): String {
    val digest = MessageDigest.getInstance("SHA-256")
    for (hash in hashes) digest.update(hash)
    return digest.digest().joinToString("") { "%02x".format(it) }
  }

  private fun readU32(bytes: ByteArray, offset: Int): Int {
    if (offset + 4 > bytes.size) throw VaultException("container truncated")
    return (bytes[offset].toInt() and 0xFF) or
      ((bytes[offset + 1].toInt() and 0xFF) shl 8) or
      ((bytes[offset + 2].toInt() and 0xFF) shl 16) or
      ((bytes[offset + 3].toInt() and 0xFF) shl 24)
  }

  private fun readString(
    bytes: ByteArray,
    offset: Int,
    length: Int,
    charset: java.nio.charset.Charset,
  ): String {
    if (offset + length > bytes.size) throw VaultException("container truncated")
    return String(bytes, offset, length, charset)
  }
}
