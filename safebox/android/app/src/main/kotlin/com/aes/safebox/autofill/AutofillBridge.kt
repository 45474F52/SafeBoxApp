package com.aes.safebox.autofill

import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.content.Context
import android.content.Intent
import android.content.SharedPreferences
import android.os.Handler
import android.os.Looper
import android.util.Base64
import com.aes.safebox.MainActivity
import com.aes.safebox.R
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import java.util.UUID
import androidx.core.content.edit

object AutofillBridge {
    private const val CHANNEL = "safebox/autofill"
    private const val PREFS = "safebox_autofill"
    private const val KEY_PENDING_HOST = "safebox_autofill_pending_host"
    private const val KEY_PENDING_REQUEST_ID = "safebox_autofill_pending_request_id"
    private const val KEY_PENDING_CREATED_AT = "safebox_autofill_pending_created_at"
    private const val PENDING_TTL_MS = 5 * 60 * 1000L
    private const val LOOKUP_THROTTLE_MS = 15_000L
    private const val CHANNEL_STATUS = "safebox_autofill_status"
    private const val CHANNEL_CONFIRM = "safebox_autofill_confirm"
    const val NOTIFICATION_ID_STATUS = 4101

    private var appContext: Context? = null
    private var prefs: SharedPreferences? = null
    private var reader: VaultReader? = null
    private var channel: MethodChannel? = null
    private var saveHandler: ((SaveData) -> Unit)? = null
    private val main = Handler(Looper.getMainLooper())

    private var lastHost: String? = null
    private var lastAt = 0L

    fun ensure(ctx: Context): VaultReader {
        appContext = ctx.applicationContext
        val p = prefs
            ?: ctx.applicationContext
                .getSharedPreferences(PREFS, Context.MODE_PRIVATE)
                .also { prefs = it }
        return reader ?: VaultReader(p).also { reader = it }
    }

    fun attach(engine: FlutterEngine, onSave: (SaveData) -> Unit) {
        saveHandler = onSave
        channel = MethodChannel(engine.dartExecutor.binaryMessenger, CHANNEL)
            .also { it.setMethodCallHandler(::onMethodCall) }

        // UI переподключился: сбрасываем возможный stale-кэш,
        // даже если Dart не успел вызвать invalidateCache() раньше.
        reader?.invalidateCache()
    }

    /// Activity уничтожена — движка больше нет. Вызовы в Dart запрещены,
    /// foreground-сервис бессмысленен: гасим, чтобы не висело уведомление.
    fun detach() {
        channel?.setMethodCallHandler(null)
        channel = null
        saveHandler = null
    }

    fun requestUnlock() {
        invokeOnMain("requestUnlock", null)
    }

    fun requestSave(data: SaveData) {
        val ch = channel
        if (ch == null) {
            saveHandler?.invoke(data)
                ?: android.util.Log.w("SafeBoxAutofill", "save dropped: no handler")
            return
        }
        invokeOnMain(
            "requestSave",
            mapOf(
                "webDomain" to data.webDomain,
                "username" to data.username,
                "password" to data.password,
            ),
        )
    }

    /// Локально пусто, vault разблокирован: фоновый cross-device lookup.
    fun onLocalMiss(ctx: Context, host: String) {
        val app = ctx.applicationContext
        appContext = app
        if (throttled(host)) return

        val requestId = UUID.randomUUID().toString()
        val ch = channel
        if (ch == null) {
            savePending(app, host, requestId)
            showOpenApp(app)
            return
        }

        showNotification(
            app,
            NOTIFICATION_ID_STATUS,
            app.getString(R.string.autofillSearchingTitle),
            app.getString(R.string.autofillSearchingBody),
            openApp = false,
            highPriority = false,
        )

        main.post {
            try {
                ch.invokeMethod(
                    "startCrossDeviceAutofillLookup",
                    mapOf("url" to host, "requestId" to requestId, "host" to host),
                    object : MethodChannel.Result {
                        override fun success(result: Any?) {
                            val status = (result as? Map<*, *>)?.get("status") as? String
                            if (status != "started") {
                                savePending(app, host, requestId)
                                showOpenApp(app)
                            }
                        }

                        override fun error(code: String, message: String?, details: Any?) {
                            savePending(app, host, requestId)
                            showOpenApp(app)
                        }

                        override fun notImplemented() {
                            savePending(app, host, requestId)
                            showOpenApp(app)
                        }
                    },
                )
            } catch (_: Exception) {
                savePending(app, host, requestId)
                showOpenApp(app)
            }
        }
    }

    /// Vault заблокирован: только pending + приглашение открыть приложение.
    fun onVaultLocked(ctx: Context, host: String) {
        val app = ctx.applicationContext
        appContext = app
        savePending(app, host, UUID.randomUUID().toString())
        if (throttled(host)) return
        showOpenApp(app)
    }

    private fun throttled(host: String): Boolean {
        val now = System.currentTimeMillis()
        if (host == lastHost && now - lastAt < LOOKUP_THROTTLE_MS) return true
        lastHost = host
        lastAt = now
        return false
    }

    private fun invokeOnMain(method: String, args: Any?) {
        val ch = channel ?: return
        main.post {
            try {
                ch.invokeMethod(method, args)
            } catch (_: Exception) {
            }
        }
    }

    // --- pending lookup: только host + requestId, TTL 5 минут ---
    private fun prefs(ctx: Context): SharedPreferences =
        prefs
            ?: ctx.applicationContext
                .getSharedPreferences(PREFS, Context.MODE_PRIVATE)
                .also { prefs = it }

    private fun savePending(ctx: Context, host: String, requestId: String) {
        prefs(ctx).edit {
            putString(KEY_PENDING_HOST, host)
            putString(KEY_PENDING_REQUEST_ID, requestId)
            putLong(KEY_PENDING_CREATED_AT, System.currentTimeMillis())
        }
    }

    private fun clearPending(ctx: Context) {
        prefs(ctx).edit {
            remove(KEY_PENDING_HOST)
            remove(KEY_PENDING_REQUEST_ID)
            remove(KEY_PENDING_CREATED_AT)
        }
    }

    private fun consumePending(ctx: Context): Map<String, Any> {
        val p = prefs(ctx)
        val host = p.getString(KEY_PENDING_HOST, null)
        val requestId = p.getString(KEY_PENDING_REQUEST_ID, null)
        val createdAt = p.getLong(KEY_PENDING_CREATED_AT, 0L)
        clearPending(ctx)

        if (host.isNullOrEmpty() || requestId.isNullOrEmpty()) {
            return mapOf("found" to false)
        }
        if (System.currentTimeMillis() - createdAt > PENDING_TTL_MS) {
            return mapOf("found" to false)
        }
        return mapOf("found" to true, "host" to host, "requestId" to requestId)
    }

    // --- уведомления: строки из Dart (ARB) либо из string resources ---
    private fun showOpenApp(ctx: Context) {
        showNotification(
            ctx,
            NOTIFICATION_ID_STATUS,
            ctx.getString(R.string.autofillOpenAppTitle),
            ctx.getString(R.string.autofillOpenAppBody),
            openApp = true,
            highPriority = false,
        )
    }

    fun showNotification(
        ctx: Context,
        id: Int,
        title: String,
        body: String,
        openApp: Boolean,
        highPriority: Boolean,
    ) {
        try {
            val manager = ctx.getSystemService(Context.NOTIFICATION_SERVICE)
                as NotificationManager
            ensureChannels(ctx, manager)

            val channelId = if (highPriority) CHANNEL_CONFIRM else CHANNEL_STATUS
            val builder = Notification.Builder(ctx, channelId)
                .setSmallIcon(R.drawable.vpn_key_24px)
                .setContentTitle(title)
                .setContentText(body)
                .setStyle(Notification.BigTextStyle().bigText(body))
                .setAutoCancel(true)

            if (openApp) {
                val intent = Intent(ctx, MainActivity::class.java).apply {
                    flags = Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_SINGLE_TOP
                }
                builder.setContentIntent(
                    PendingIntent.getActivity(
                        ctx,
                        id,
                        intent,
                        PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
                    ),
                )
            }

            manager.notify(id, builder.build())
        } catch (_: Exception) {
        }
    }

    private fun ensureChannels(ctx: Context, manager: NotificationManager) {
        if (manager.getNotificationChannel(CHANNEL_STATUS) == null) {
            manager.createNotificationChannel(
                NotificationChannel(
                    CHANNEL_STATUS,
                    ctx.getString(R.string.autofillChannelStatus),
                    NotificationManager.IMPORTANCE_LOW,
                ),
            )
        }
        if (manager.getNotificationChannel(CHANNEL_CONFIRM) == null) {
            manager.createNotificationChannel(
                NotificationChannel(
                    CHANNEL_CONFIRM,
                    ctx.getString(R.string.autofillChannelConfirm),
                    NotificationManager.IMPORTANCE_HIGH,
                ),
            )
        }
    }

    private fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        val r = reader
        when (call.method) {
            "updateVaultKey" -> {
                val key = call.argument<String>("vaultKey")
                val dir = call.argument<String>("vaultDir")
                if (key == null || dir == null) {
                    result.error("INVALID_ARG", "vaultKey/vaultDir is null", null)
                    return
                }
                val bytes = Base64.decode(key, Base64.DEFAULT)
                try {
                    r?.storeVaultKey(bytes, dir)
                    result.success(true)
                } finally {
                    bytes.fill(0)
                }
            }

            "clearVaultKey" -> {
                r?.clearVaultKey()
                result.success(true)
            }

            "invalidateCache" -> {
                r?.invalidateCache()
                result.success(true)
            }

            "showAutofillNotification" -> {
                val ctx = appContext
                if (ctx == null) {
                    result.success(false)
                    return
                }
                showNotification(
                    ctx,
                    call.argument<Int>("id") ?: NOTIFICATION_ID_STATUS,
                    call.argument<String>("title") ?: "",
                    call.argument<String>("body") ?: "",
                    call.argument<Boolean>("openApp") ?: false,
                    call.argument<Boolean>("highPriority") ?: false,
                )
                result.success(true)
            }

            "consumePendingCrossDeviceAutofillLookup" -> {
                val ctx = appContext
                if (ctx == null) {
                    result.success(mapOf("found" to false))
                    return
                }
                result.success(consumePending(ctx))
            }

            else -> result.notImplemented()
        }
    }
}