package com.aes.safebox

import android.app.PendingIntent
import android.app.assist.AssistStructure
import android.content.Intent
import android.os.Build
import android.os.CancellationSignal
import android.os.Handler
import android.os.Looper
import android.service.autofill.*
import android.util.Log
import android.view.autofill.AutofillId
import android.view.autofill.AutofillValue
import android.widget.RemoteViews
import androidx.annotation.RequiresApi
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import android.service.autofill.Presentations

import android.view.View

@RequiresApi(Build.VERSION_CODES.O)
class SafeBoxAutofillService : AutofillService() {

    companion object {
        private const val TAG = "SafeBoxAutofill"
        private const val CHANNEL = "com.safebox.autofill/methods"
        private const val REQUEST_CODE_AUTH = 1001
    }

    private var flutterEngine: FlutterEngine? = null
    private var methodChannel: MethodChannel? = null

    override fun onCreate() {
        super.onCreate()
        initFlutterEngine()
    }

    private fun initFlutterEngine() {
        try {
            flutterEngine = FlutterEngine(this)
            methodChannel = MethodChannel(
                flutterEngine!!.dartExecutor.binaryMessenger,
                CHANNEL
            )
            Log.d(TAG, "FlutterEngine initialized successfully")
        } catch (e: Exception) {
            Log.e(TAG, "Failed to init FlutterEngine", e)
            flutterEngine = null
            methodChannel = null
        }
    }

    private fun collectViews(node: AssistStructure.ViewNode, views: MutableList<AssistStructure.ViewNode>) {
        views.add(node)
        for (i in 0 until node.childCount) {
            collectViews(node.getChildAt(i), views)
        }
    }

    @RequiresApi(Build.VERSION_CODES.S)
    override fun onFillRequest(
        request: FillRequest,
        cancellationSignal: CancellationSignal,
        callback: FillCallback
    ) {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.S) {
            callback.onSuccess(null)
            return
        }

        val fillContext = request.fillContexts.last()

        val views = mutableListOf<AssistStructure.ViewNode>()
        val structure = fillContext.structure
        for (i in 0 until structure.windowNodeCount) {
            val windowNode = structure.getWindowNodeAt(i)
            windowNode.rootViewNode?.let { collectViews(it, views) }
        }

        Log.d(TAG, "onFillRequest: ${views.size} views found in structure")

        val fillTargets = findFillTargets(views)
        if (fillTargets.isEmpty()) {
            Log.d(TAG, "No fillable fields found")
            callback.onSuccess(null)
            return
        }

        Log.d(TAG, "Waiting for Flutter engine to be ready...")
        Handler(Looper.getMainLooper()).postDelayed({
            try {
                processFillRequest(fillTargets, callback)
            } catch (e: Exception) {
                Log.e(TAG, "Exception in processFillRequest", e)
                callback.onFailure(e.toString())
            }
        }, 1500)
    }

    private fun processFillRequest(
        targets: List<FillTarget>,
        callback: FillCallback
    ) {
        checkVaultUnlockedWithTimeout({ isUnlocked ->
            if (!isUnlocked) {
                showAuthDialog(targets, callback)
            } else {
                fetchAndFill(targets, callback)
            }
        }, 3000)
    }

    @RequiresApi(Build.VERSION_CODES.S)
    private fun findFillTargets(views: List<AssistStructure.ViewNode>): List<FillTarget> {
        val targets = mutableListOf<FillTarget>()

        for (view in views) {
            val hints = view.autofillHints ?: continue
            val id = view.autofillId ?: continue

            val type = when {
                hints.contains(View.AUTOFILL_HINT_USERNAME) ||
                        hints.contains(View.AUTOFILL_HINT_EMAIL_ADDRESS) -> FieldType.USERNAME
                hints.contains(View.AUTOFILL_HINT_PASSWORD) ||
                        hints.contains("current-password") ||
                        hints.contains("new-password") -> FieldType.PASSWORD
                else -> {
                    Log.w(TAG, "Skipping view with unknown hints: ${hints.joinToString()}")
                    continue
                }
            }

            targets.add(FillTarget(id, type, view.autofillValue))
        }

        Log.d(TAG, "Found ${targets.size} targets")
        return targets
    }

    private fun showAuthDialog(
        targets: List<FillTarget>,
        callback: FillCallback
    ) {
        Log.d(TAG, "Showing Auth Dialog")

        val authIds = targets.map { it.id }.toTypedArray()
        val authIntent = Intent(this, AutofillAuthActivity::class.java)
        val pendingIntent = PendingIntent.getActivity(
            this, REQUEST_CODE_AUTH, authIntent,
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
        )

        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
            val presentations = Presentations.Builder().build();
            val response = FillResponse.Builder().setAuthentication(authIds, pendingIntent.intentSender, presentations).build();
            callback.onSuccess(response)
        } else {
            val views = RemoteViews(packageName, R.layout.autofill_item).apply {
                setTextViewText(R.id.username, "Unlock SafeBox")
            }
            val response = FillResponse.Builder().setAuthentication(authIds, pendingIntent.intentSender, views).build()
            callback.onSuccess(response)
        }
    }

    private fun checkVaultUnlockedWithTimeout(callback: (Boolean) -> Unit, timeoutMs: Long) {
        if (methodChannel == null) {
            Log.e(TAG, "methodChannel is NULL. Assuming vault locked.")
            callback(false)
            return
        }

        val handler = Handler(Looper.getMainLooper())
        var responded = false

        val timeoutRunnable = Runnable {
            if (!responded) {
                responded = true
                Log.w(TAG, "TIMEOUT: Flutter did not respond in ${timeoutMs}ms. Assuming vault locked.")
                callback(false)
            }
        }
        handler.postDelayed(timeoutRunnable, timeoutMs)

        Log.d(TAG, "Calling method 'autofill.is_unlocked'...")
        methodChannel?.invokeMethod("autofill.is_unlocked", null, object : MethodChannel.Result {
            override fun success(result: Any?) {
                if (!responded) {
                    responded = true
                    handler.removeCallbacks(timeoutRunnable)
                    val unlocked = result as? Boolean ?: false
                    Log.d(TAG, "Flutter responded SUCCESS: $unlocked")
                    callback(unlocked)
                }
            }

            override fun error(code: String, message: String?, details: Any?) {
                if (!responded) {
                    responded = true
                    handler.removeCallbacks(timeoutRunnable)
                    Log.e(TAG, "Flutter responded ERROR: $code - $message")
                    callback(false)
                }
            }

            override fun notImplemented() {
                if (!responded) {
                    responded = true
                    handler.removeCallbacks(timeoutRunnable)
                    Log.e(TAG, "Flutter method NOT IMPLEMENTED")
                    callback(false)
                }
            }
        })
    }

    private fun checkVaultUnlocked(callback: (Boolean) -> Unit) {
        methodChannel?.invokeMethod(
            "autofill.is_unlocked",
            null,
            object : MethodChannel.Result {
                override fun success(result: Any?) {
                    val unlocked = result as? Boolean ?: false
                    Log.d(TAG, "Vault unlocked: $unlocked")
                    callback(unlocked)
                }
                override fun error(code: String, message: String?, details: Any?) {
                    Log.e(TAG, "Check unlock error: $code")
                    callback(false)
                }
                override fun notImplemented() {
                    Log.w(TAG, "is_unlocked not implemented")
                    callback(false)
                }
            }
        )
    }

    private fun fetchAndFill(
        targets: List<FillTarget>,
        callback: FillCallback
    ) {
        Log.d(TAG, "Fetching credentials...")
        val domain = applicationContext.packageName

        methodChannel?.invokeMethod(
            "autofill.lookup",
            mapOf(
                "domain" to domain,
                "package" to applicationContext.packageName,
                "fields" to targets.map { it.type.name }
            ),
            object : MethodChannel.Result {
                override fun success(result: Any?) {
                    @Suppress("UNCHECKED_CAST")
                    val credentials = (result as? List<Map<String, Any>>)?.mapNotNull { map ->
                        try { Credential.fromMap(map) } catch (e: Exception) { null }
                    }

                    if (credentials.isNullOrEmpty()) {
                        Log.d(TAG, "No credentials found")
                        callback.onSuccess(null)
                    } else {
                        Log.d(TAG, "Found ${credentials.size} credentials")
                        val response = buildFillResponse(targets, credentials)
                        callback.onSuccess(response)
                    }
                }
                override fun error(code: String, message: String?, details: Any?) {
                    Log.e(TAG, "Lookup error: $code - $message")
                    callback.onSuccess(null)
                }
                override fun notImplemented() {
                    Log.e(TAG, "Lookup not implemented")
                    callback.onSuccess(null)
                }
            }
        )
    }

    private fun buildFillResponse(
        targets: List<FillTarget>,
        credentials: List<Credential>
    ): FillResponse {
        val builder = FillResponse.Builder()

        for (credential in credentials) {
            val presentation = RemoteViews(packageName, R.layout.autofill_item).apply {
                setTextViewText(R.id.username, credential.username ?: "No username")
                setTextViewText(R.id.description, credential.description ?: credential.url ?: "")
            }

            val dataset = Dataset.Builder(presentation).apply {
                setId(credential.id)
                for (target in targets) {
                    val value = when (target.type) {
                        FieldType.USERNAME -> credential.username
                        FieldType.PASSWORD -> credential.password
                    }
                    if (!value.isNullOrEmpty()) {
                        setValue(target.id, AutofillValue.forText(value))
                    }
                }
            }.build()

            builder.addDataset(dataset)
        }

        return builder.build()
    }

    override fun onSaveRequest(request: SaveRequest, callback: SaveCallback) {
        callback.onSuccess()
    }

    override fun onDestroy() {
        flutterEngine?.destroy()
        super.onDestroy()
    }

    data class FillTarget(
        val id: AutofillId,
        val type: FieldType,
        val currentValue: AutofillValue?
    )

    enum class FieldType {
        USERNAME, PASSWORD
    }
}