package com.rawat.rawat

import android.app.Activity
import android.content.ActivityNotFoundException
import android.content.Intent
import android.content.pm.PackageManager
import android.net.Uri
import android.os.Build
import androidx.core.content.FileProvider
import com.rawat.rawat.widget.RawatWidgetStore
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.io.File

class MainActivity : FlutterActivity() {
    private var pendingDocResult: MethodChannel.Result? = null
    private var pendingDocBytes: ByteArray? = null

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
                        RawatWidgetStore.saveSnapshotJson(applicationContext, json)
                    }
                    result.success(null)
                }
                "consumePendingCompletions" -> {
                    result.success(RawatWidgetStore.consumePendingCompletions(applicationContext))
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
                        result.success(
                            launchShareFile(
                                fileName = fileName,
                                mimeType = mimeType.ifEmpty { "application/octet-stream" },
                                subject = subject,
                                bytes = bytes,
                            ),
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
            @Suppress("DEPRECATION")
            startActivityForResult(intent, REQ_CREATE_DOCUMENT)
        } catch (_: ActivityNotFoundException) {
            pendingDocResult = null
            pendingDocBytes = null
            result.success(false)
        }
    }

    @Suppress("DEPRECATION")
    override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?) {
        super.onActivityResult(requestCode, resultCode, data)
        if (requestCode != REQ_CREATE_DOCUMENT) {
            return
        }
        val result = pendingDocResult
        val bytes = pendingDocBytes
        pendingDocResult = null
        pendingDocBytes = null
        if (result == null || bytes == null) {
            return
        }
        if (resultCode != Activity.RESULT_OK || data?.data == null) {
            result.success(false)
            return
        }
        try {
            contentResolver.openOutputStream(data.data!!)?.use { out ->
                out.write(bytes)
                out.flush()
            }
            result.success(true)
        } catch (_: Exception) {
            result.success(false)
        }
    }

    private fun launchShareFile(
        fileName: String,
        mimeType: String,
        subject: String,
        bytes: ByteArray,
    ): Boolean {
        return try {
            val exportDir = File(cacheDir, "exports").apply { mkdirs() }
            val safeName = File(fileName).name
            val outFile = File(exportDir, safeName)
            outFile.writeBytes(bytes)
            val contentUri = FileProvider.getUriForFile(
                this,
                "$packageName.fileprovider",
                outFile,
            )
            val sendIntent = Intent(Intent.ACTION_SEND).apply {
                type = mimeType
                putExtra(Intent.EXTRA_STREAM, contentUri)
                if (subject.isNotEmpty()) {
                    putExtra(Intent.EXTRA_SUBJECT, subject)
                }
                addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION)
            }
            startActivity(Intent.createChooser(sendIntent, safeName))
            true
        } catch (_: Exception) {
            false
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
        private const val REQ_CREATE_DOCUMENT = 9101
    }
}
