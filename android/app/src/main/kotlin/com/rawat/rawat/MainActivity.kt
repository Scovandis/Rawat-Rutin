package com.rawat.rawat

import android.content.ActivityNotFoundException
import android.content.Intent
import android.content.pm.PackageManager
import android.net.Uri
import android.os.Build
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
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
                else -> result.notImplemented()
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
    }
}
