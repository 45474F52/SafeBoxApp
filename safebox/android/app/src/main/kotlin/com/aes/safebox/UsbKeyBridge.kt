package com.aes.safebox

import android.app.Activity
import android.content.Context
import android.content.Intent
import android.net.Uri
import android.os.Environment
import android.os.storage.StorageManager
import android.provider.DocumentsContract
import androidx.activity.result.ActivityResultLauncher
import androidx.activity.result.contract.ActivityResultContracts
import io.flutter.embedding.android.FlutterFragmentActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import androidx.core.net.toUri

/**
 * USB-ключ через SAF. drivePath = tree-URI флешки.
 * Grant одноразовый (takePersistableUriPermission), далее авто-доступ.
 * Регистрация лаунчера — в конструкторе (onCreate, до STARTED).
 */
class UsbKeyBridge(private val activity: FlutterFragmentActivity) {
  private val provider = "com.android.externalstorage.documents"
  private val keyFile = "safebox_usb_key.json"
  private var pendingGrant: MethodChannel.Result? = null

  private val grantLauncher: ActivityResultLauncher<Intent> =
    activity.registerForActivityResult(
      ActivityResultContracts.StartActivityForResult()
    ) { result -> onGrantResult(result.resultCode, result.data) }

  fun attach(engine: FlutterEngine) {
    MethodChannel(engine.dartExecutor.binaryMessenger, "safebox/usb_key")
      .setMethodCallHandler { call, result ->
        when (call.method) {
          "getDrives" -> result.success(getDrives())
          "grantDrive" -> startGrant(result)
          "readKeyFile" -> {
            val path = call.argument<String>("path")
            if (path == null) result.error("arg", "path", null)
            else result.success(read(path))
          }

          "writeKeyFile" -> {
            val path = call.argument<String>("path")
            val content = call.argument<String>("content")
            if (path == null || content == null) {
              result.error("arg", "path/content", null)
            } else {
              try {
                write(path, content); result.success(null)
              } catch (e: Exception) {
                result.error("io", e.message, null)
              }
            }
          }

          "deleteKeyFile" -> {
            val path = call.argument<String>("path")
            if (path == null) result.error("arg", "path", null)
            else result.success(delete(path))
          }

          else -> result.notImplemented()
        }
      }
  }

  fun detach() {
    try {
      pendingGrant?.success(null)
    } catch (_: Exception) {
    }
    pendingGrant = null
  }

  private fun startGrant(result: MethodChannel.Result) {
    if (pendingGrant != null) {
      result.success(null); return
    }
    pendingGrant = result
    val intent = Intent(Intent.ACTION_OPEN_DOCUMENT_TREE).addFlags(
      Intent.FLAG_GRANT_READ_URI_PERMISSION or
        Intent.FLAG_GRANT_WRITE_URI_PERMISSION or
        Intent.FLAG_GRANT_PERSISTABLE_URI_PERMISSION
    )
    grantLauncher.launch(intent)
  }

  private fun onGrantResult(resultCode: Int, data: Intent?) {
    val r = pendingGrant ?: return
    pendingGrant = null
    val uri = data?.data
    if (resultCode != Activity.RESULT_OK || data == null || uri == null) {
      r.success(null); return
    }

    val read = Intent.FLAG_GRANT_READ_URI_PERMISSION
    val write = Intent.FLAG_GRANT_WRITE_URI_PERMISSION
    val masked = data.flags and (read or write)
    val candidates = if (masked != 0) listOf(masked) else listOf(read or write, read)

    var persisted = false
    for (f in candidates) {
      try {
        activity.contentResolver.takePersistableUriPermission(uri, f)
        persisted = true
        break
      } catch (_: Exception) {
      }
    }
    if (!persisted) {
      r.success(null); return
    }

    val uuid = DocumentsContract.getTreeDocumentId(uri).trimEnd(':')
    r.success(mapOf("path" to uri.toString(), "displayName" to uuid))
  }

  private fun getDrives(): List<Map<String, Any>> {
    val sm = activity.getSystemService(Context.STORAGE_SERVICE) as StorageManager
    val out = mutableListOf<Map<String, Any>>()
    for (v in sm.storageVolumes) {
      if (!v.isRemovable || v.isEmulated) continue
      if (v.state != Environment.MEDIA_MOUNTED) continue
      val uuid = v.uuid ?: continue
      val tree = DocumentsContract.buildTreeDocumentUri(provider, "$uuid:")
      if (!hasPermission(tree)) continue
      out.add(
        mapOf(
          "path" to tree.toString(),
          "displayName" to (v.getDescription(activity) ?: uuid)
        )
      )
    }
    return out
  }

  private fun hasPermission(tree: Uri): Boolean =
    activity.contentResolver.persistedUriPermissions.any {
      it.uri == tree && it.isReadPermission
    }

  private fun childDoc(tree: Uri): Uri {
    val root = DocumentsContract.getTreeDocumentId(tree)
    return DocumentsContract.buildDocumentUriUsingTree(tree, "$root$keyFile")
  }

  private fun exists(doc: Uri): Boolean = try {
    activity.contentResolver.query(
      doc,
      null,
      null,
      null,
      null
    )?.use { it.moveToFirst() } ?: false
  } catch (_: Exception) {
    false
  }

  private fun read(path: String): String? {
    val doc = childDoc(path.toUri())
    if (!exists(doc)) return null
    return activity.contentResolver.openInputStream(doc)?.use {
      it.readBytes().toString(Charsets.UTF_8)
    }
  }

  private fun write(path: String, content: String) {
    val tree = path.toUri()
    val resolver = activity.contentResolver
    val doc = childDoc(tree)
    val target = if (exists(doc)) doc
    else DocumentsContract.createDocument(
      resolver,
      tree,
      "application/json",
      keyFile
    )
      ?: throw IllegalStateException("createDocument failed")
    resolver.openOutputStream(target, "wt")?.use {
      it.write(content.toByteArray(Charsets.UTF_8))
    } ?: throw IllegalStateException("openOutputStream failed")
  }

  private fun delete(path: String): Boolean {
    val doc = childDoc(path.toUri())
    return exists(doc)
      && DocumentsContract.deleteDocument(activity.contentResolver, doc)
  }
}
