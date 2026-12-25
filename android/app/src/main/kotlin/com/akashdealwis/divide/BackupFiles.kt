package com.akashdealwis.divide

import android.app.Activity
import android.content.ActivityNotFoundException
import android.content.Intent
import android.net.Uri
import android.provider.DocumentsContract
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodChannel
import java.io.ByteArrayOutputStream
import java.io.IOException
import kotlin.concurrent.thread

/**
 * Saves and opens backup files with Android's own file screens. They need no permission and
 * include Google Drive.
 */
class BackupFiles(private val activity: Activity, messenger: BinaryMessenger) {
    /** Gets the chosen file, or null, once the file screen has closed. */
    private var onChosen: ((Uri?) -> Unit)? = null

    init {
        MethodChannel(messenger, "com.akashdealwis.divide/backup")
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "save" -> {
                        val bytes = call.argument<ByteArray>("bytes")!!
                        val screen = Intent(Intent.ACTION_CREATE_DOCUMENT)
                            .setType(TYPE)
                            .putExtra(Intent.EXTRA_TITLE, call.argument<String>("name"))
                        choose(screen, result) { uri ->
                            if (uri == null) {
                                result.success(false)
                            } else {
                                inBackground(result) { write(uri, bytes) }
                            }
                        }
                    }
                    "open" ->
                        // Every type, because file apps disagree about unknown ones.
                        choose(Intent(Intent.ACTION_OPEN_DOCUMENT).setType("*/*"), result) { uri ->
                            if (uri == null) {
                                result.success(null)
                            } else {
                                inBackground(result) { read(uri) }
                            }
                        }
                    else -> result.notImplemented()
                }
            }
    }

    fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?) {
        if (requestCode != REQUEST_CODE) return
        val callback = onChosen
        onChosen = null
        callback?.invoke(if (resultCode == Activity.RESULT_OK) data?.data else null)
    }

    private fun choose(screen: Intent, result: MethodChannel.Result, callback: (Uri?) -> Unit) {
        if (onChosen != null) {
            result.error("busy", "Another screen is already open", null)
            return
        }
        try {
            onChosen = callback
            @Suppress("DEPRECATION")
            activity.startActivityForResult(
                screen.addCategory(Intent.CATEGORY_OPENABLE),
                REQUEST_CODE,
            )
        } catch (e: ActivityNotFoundException) {
            onChosen = null
            result.error("unavailable", e.message, null)
        }
    }

    /** Cloud files can take a while, so the app must not wait for them. */
    private fun inBackground(result: MethodChannel.Result, work: () -> Any) = thread {
        // File apps are other people's code and fail in ways of their own.
        val answer = runCatching(work)
        activity.runOnUiThread {
            answer.fold(
                { result.success(it) },
                { result.error("failed", it.message, null) },
            )
        }
    }

    private fun write(uri: Uri, bytes: ByteArray): Boolean {
        try {
            val output = activity.contentResolver.openOutputStream(uri, "wt")
                ?: throw IOException("The file did not open")
            output.use { it.write(bytes) }
            return true
        } catch (e: Exception) {
            // Half a backup would look like a whole one.
            runCatching { DocumentsContract.deleteDocument(activity.contentResolver, uri) }
            throw e
        }
    }

    private fun read(uri: Uri): ByteArray {
        val input = activity.contentResolver.openInputStream(uri)
            ?: throw IOException("The file did not open")
        return input.use {
            val content = ByteArrayOutputStream()
            val part = ByteArray(64 * 1024)
            while (true) {
                val count = it.read(part)
                if (count < 0) break
                content.write(part, 0, count)
                // A video chosen by mistake would fill the memory. What is cut off is
                // still refused, because it is not a whole backup.
                if (content.size() > LARGEST) break
            }
            content.toByteArray()
        }
    }

    private companion object {
        const val REQUEST_CODE = 4202
        const val TYPE = "application/octet-stream"
        const val LARGEST = 64 * 1024 * 1024
    }
}
