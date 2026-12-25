package com.akashdealwis.divide

import android.app.Activity
import android.content.ActivityNotFoundException
import android.content.Intent
import android.net.Uri
import android.os.Build
import android.provider.Settings
import androidx.core.content.FileProvider
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodChannel
import java.io.File

/** Android's side of in-app updates: the install permission and the installer. */
class UpdateInstaller(private val activity: Activity, messenger: BinaryMessenger) {
    /** Answers Flutter once the Android screen that was opened has closed. */
    private var onScreenClosed: (() -> Unit)? = null

    init {
        MethodChannel(messenger, "com.akashdealwis.divide/update")
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "cacheDir" -> result.success(activity.cacheDir.path)
                    "canInstall" -> result.success(canInstall())
                    "askToAllowInstalls" ->
                        if (canInstall()) {
                            result.success(true)
                        } else {
                            open(permissionScreen(), result) { result.success(canInstall()) }
                        }
                    "install" ->
                        open(installScreen(File(call.arguments as String)), result) {
                            result.success(null)
                        }
                    else -> result.notImplemented()
                }
            }
    }

    fun onActivityResult(requestCode: Int) {
        if (requestCode != REQUEST_CODE) return
        val callback = onScreenClosed
        onScreenClosed = null
        callback?.invoke()
    }

    private fun canInstall() =
        Build.VERSION.SDK_INT < Build.VERSION_CODES.O ||
            activity.packageManager.canRequestPackageInstalls()

    private fun permissionScreen() = Intent(
        Settings.ACTION_MANAGE_UNKNOWN_APP_SOURCES,
        Uri.parse("package:${activity.packageName}"),
    )

    private fun installScreen(apk: File) = Intent(Intent.ACTION_VIEW)
        .setDataAndType(
            FileProvider.getUriForFile(activity, "${activity.packageName}.updates", apk),
            "application/vnd.android.package-archive",
        )
        .addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION)

    private fun open(screen: Intent, result: MethodChannel.Result, onClosed: () -> Unit) {
        if (onScreenClosed != null) {
            result.error("busy", "Another screen is already open", null)
            return
        }
        try {
            onScreenClosed = onClosed
            @Suppress("DEPRECATION")
            activity.startActivityForResult(screen, REQUEST_CODE)
        } catch (e: ActivityNotFoundException) {
            onScreenClosed = null
            result.error("unavailable", e.message, null)
        } catch (e: SecurityException) {
            onScreenClosed = null
            result.error("unavailable", e.message, null)
        }
    }

    private companion object {
        const val REQUEST_CODE = 4201
    }
}
