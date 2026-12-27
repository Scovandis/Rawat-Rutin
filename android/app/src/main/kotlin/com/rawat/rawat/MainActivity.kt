package com.rawat.rawat

import android.app.Activity
import android.content.ActivityNotFoundException
import android.content.Intent
import android.content.pm.PackageManager
import android.net.Uri
import android.os.Build
import android.os.Handler
import android.os.Looper
import androidx.activity.result.contract.ActivityResultContracts
import androidx.core.content.FileProvider
import com.rawat.rawat.widget.RawatWidgetStore
import io.flutter.embedding.android.FlutterFragmentActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.io.File
import java.util.concurrent.ExecutorService
import java.util.concurrent.Executors

class MainActivity : FlutterFragmentActivity() {
    private val ioExecutor: ExecutorService = Executors.newSingleThreadExecutor()
    private val mainHandler = Handler(Looper.getMainLooper())
    private var pendingDocResult: MethodChannel.Result? = null
    private var pendingDocBytes: ByteArray? = null

    private val createDocumentLauncher = registerForActivityResult(
        ActivityResultContracts.StartActivityForResult(),
    ) { activityResult ->
        val result = pendingDocResult
        val bytes = pendingDocBytes
        pendingDocResult = null
        pendingDocBytes = null
        if (result == null || bytes == null) {
            return@registerForActivityResult
        }
        val uri = activityResult.data?.data
        if (activityResult.resultCode != Activity.RESULT_OK || uri == null) {
            result.success(false)
            return@registerForActivityResult
        }
        ioExecutor.execute {
            val wrote = try {
                contentResolver.openOutputStream(uri)?.use { out ->
                    out.write(bytes)
                    out.flush()
                    true
                } ?: false
            } catch (_: Exception) {
                false
            }
            mainHandler.post {
                if (!isDestroyed) {
                    result.success(wrote)
                }
            }
        }
    }

    override fun onDestroy() {
        pendingDocResult?.success(false)
        pendingDocResult = null
        pendingDocBytes = null
        ioExecutor.shutdown()
        super.onDestroy()
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            WIDGET_CHANNEL,
        ).setMethodCallHandler { call, result ->
            when (call.method) {
                "syncSnapshot" -> {
                    val json = call.argument<String>("snapshotJson").orEmpty()
                    if (json.isNotEmpty()) {
                        val appCtx = applicationContext
                        ioExecutor.execute {
                            RawatWidgetStore.saveSnapshotJson(appCtx, json)
                        }
                    }
                    result.success(null)
                }
                "consumePendingCompletions" -> {
                    val appCtx = applicationContext
                    ioExecutor.execute {
                        val consumed = RawatWidgetStore.consumePendingCompletions(appCtx)
                        mainHandler.post {
                            if (!isDestroyed) {
                                result.success(consumed)
                            }
                        }
                    }
                }
                else -> result.notImplemented()
            }
        }
        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            SUPPORT_CHANNEL,
        ).setMethodCallHandler { call, result ->
            when (call.method) {
                "openUrl" -> {
                    val url = call.argument<String>("url")?.trim().orEmpty()
                    if (url.isEmpty()) {
                        result.success(false)
                    } else {
                        result.success(launchViewUrl(url))
                    }
                }
                "sendFeedbackEmail" -> {
                    val address = call.argument<String>("address")?.trim().orEmpty()
                    val subjectPrefix = call.argument<String>("subjectPrefix")?.trim().orEmpty()
                    val prompt = call.argument<String>("prompt").orEmpty()
                    val deviceInfoHeader = call.argument<String>("deviceInfoHeader").orEmpty()
                    val languageTag = call.argument<String>("languageTag").orEmpty()
                    if (address.isEmpty()) {
                        result.success(false)
                    } else {
                        result.success(
                            launchFeedbackEmail(
                                address = address,
                                subjectPrefix = subjectPrefix,
                                prompt = prompt,
                                deviceInfoHeader = deviceInfoHeader,
                                languageTag = languageTag,
                            ),
                        )
                    }
                }
                "saveBytesToDocument" -> {
                    val fileName = call.argument<String>("fileName")?.trim().orEmpty()
                    val mimeType = call.argument<String>("mimeType")?.trim().orEmpty()
                    val bytes = call.argument<ByteArray>("bytes")
                    if (fileName.isEmpty() || bytes == null || pendingDocResult != null) {
                        result.success(false)
                    } else {
                        launchCreateDocument(
                            fileName = fileName,
                            mimeType = mimeType.ifEmpty { "application/octet-stream" },
                            bytes = bytes,
                            result = result,
                        )
                    }
                }
                "shareTempFile" -> {
                    val fileName = call.argument<String>("fileName")?.trim().orEmpty()
                    val mimeType = call.argument<String>("mimeType")?.trim().orEmpty()
                    val subject = call.argument<String>("subject").orEmpty()
                    val bytes = call.argument<ByteArray>("bytes")
                    if (fileName.isEmpty() || bytes == null) {
                        result.success(false)
                    } else {
                        launchShareFileAsync(
                            fileName = fileName,
                            mimeType = mimeType.ifEmpty { "application/octet-stream" },
                            subject = subject,
                            bytes = bytes,
                            result = result,
                        )
                    }
                }
                else -> result.notImplemented()
            }
        }
    }

    private fun launchCreateDocument(
        fileName: String,
        mimeType: String,
        bytes: ByteArray,
        result: MethodChannel.Result,
    ) {
        val intent = Intent(Intent.ACTION_CREATE_DOCUMENT).apply {
            addCategory(Intent.CATEGORY_OPENABLE)
            type = mimeType
            putExtra(Intent.EXTRA_TITLE, fileName)
        }
        try {
            pendingDocResult = result
            pendingDocBytes = bytes
            createDocumentLauncher.launch(intent)
        } catch (_: ActivityNotFoundException) {
            pendingDocResult = null
            pendingDocBytes = null
            result.success(false)
        }
    }

    private fun launchShareFileAsync(
        fileName: String,
        mimeType: String,
        subject: String,
        bytes: ByteArray,
        result: MethodChannel.Result,
    ) {
        val safeName = File(fileName).name
        if (safeName.isBlank()) {
            result.success(false)
            return
        }
        ioExecutor.execute {
            val contentUri = try {
                val exportDir = File(cacheDir, "exports").apply { mkdirs() }
                val outFile = File(exportDir, safeName)
                outFile.writeBytes(bytes)
                FileProvider.getUriForFile(
                    this,
                    "$packageName.fileprovider",
                    outFile,
                )
            } catch (_: Exception) {
                null
            }
            mainHandler.post {
                if (isDestroyed) {
                    return@post
                }
                if (contentUri == null) {
                    result.success(false)
                    return@post
                }
                val sendIntent = Intent(Intent.ACTION_SEND).apply {
                    type = mimeType
                    putExtra(Intent.EXTRA_STREAM, contentUri)
                    if (subject.isNotEmpty()) {
                        putExtra(Intent.EXTRA_SUBJECT, subject)
                    }
                    addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION)
                }
                try {
                    startActivity(Intent.createChooser(sendIntent, safeName))
                    result.success(true)
                } catch (_: Exception) {
                    result.success(false)
                }
            }
        }
    }

    private fun launchViewUrl(url: String): Boolean {
        val intent = Intent(Intent.ACTION_VIEW, Uri.parse(url))
        return try {
            startActivity(intent)
            true
        } catch (_: ActivityNotFoundException) {
            false
        }
    }

    @Suppress("DEPRECATION")
    private fun launchFeedbackEmail(
        address: String,
        subjectPrefix: String,
        prompt: String,
        deviceInfoHeader: String,
        languageTag: String,
    ): Boolean {
        val pkgInfo = try {
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
                packageManager.getPackageInfo(
                    packageName,
                    PackageManager.PackageInfoFlags.of(0),
                )
            } else {
                packageManager.getPackageInfo(packageName, 0)
            }
        } catch (_: Exception) {
            null
        }
        val versionName = pkgInfo?.versionName ?: "1.0.0"
        val versionCode = if (pkgInfo != null && Build.VERSION.SDK_INT >= Build.VERSION_CODES.P) {
            pkgInfo.longVersionCode
        } else {
            pkgInfo?.versionCode?.toLong() ?: 1L
        }
        val subject = "$subjectPrefix $versionName".trim()
        val deviceInfo = listOf(
            "App: RawatRutin $versionName ($versionCode)",
            "Android: ${Build.VERSION.RELEASE} (API ${Build.VERSION.SDK_INT})",
            "Device: ${Build.MANUFACTURER} ${Build.MODEL}",
            "Language: $languageTag",
        ).joinToString("\n")
        val body = "$prompt\n\n\n\n----------\n$deviceInfoHeader\n$deviceInfo\n"

        // mailto dengan subject & body di URI agar kompatibel lintas aplikasi email Android.
        val mailtoUri = Uri.parse(
            "mailto:$address?subject=${Uri.encode(subject)}&body=${Uri.encode(body)}",
        )
        val intent = Intent(Intent.ACTION_SENDTO, mailtoUri).apply {
            putExtra(Intent.EXTRA_EMAIL, arrayOf(address))
            putExtra(Intent.EXTRA_SUBJECT, subject)
            putExtra(Intent.EXTRA_TEXT, body)
        }
        return try {
            startActivity(intent)
            true
        } catch (_: ActivityNotFoundException) {
            false
        }
    }

    companion object {
        private const val SUPPORT_CHANNEL = "com.rawat.rawat/support"
        private const val WIDGET_CHANNEL = "com.rawat.rawat/widget"
    }
}
