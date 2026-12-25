package com.akashdealwis.divide

import android.app.Activity
import android.app.KeyguardManager
import android.content.ActivityNotFoundException
import android.content.Context
import android.hardware.biometrics.BiometricManager.Authenticators
import android.hardware.biometrics.BiometricPrompt
import android.os.Build
import android.os.CancellationSignal
import androidx.annotation.RequiresApi
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodChannel

/** Asks for the fingerprint, face or PIN that already unlocks the phone. */
class PhoneLock(private val activity: Activity, messenger: BinaryMessenger) {
    private val keyguard =
        activity.getSystemService(Context.KEYGUARD_SERVICE) as KeyguardManager

    /** Waits for the answer of the older PIN screen. */
    private var onAnswer: ((Boolean) -> Unit)? = null

    init {
        MethodChannel(messenger, "com.akashdealwis.divide/lock")
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "available" -> result.success(keyguard.isDeviceSecure)
                    "ask" -> ask(call.arguments as String) { result.success(it) }
                    "hideInRecents" -> {
                        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
                            activity.setRecentsScreenshotEnabled(!(call.arguments as Boolean))
                        }
                        result.success(null)
                    }
                    else -> result.notImplemented()
                }
            }
    }

    fun onActivityResult(requestCode: Int, resultCode: Int) {
        if (requestCode != REQUEST_CODE) return
        val callback = onAnswer
        onAnswer = null
        callback?.invoke(resultCode == Activity.RESULT_OK)
    }

    private fun ask(title: String, answer: (Boolean) -> Unit) {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.R) {
            askWithPrompt(title, answer)
        } else {
            askWithScreen(title, answer)
        }
    }

    @RequiresApi(Build.VERSION_CODES.R)
    private fun askWithPrompt(title: String, answer: (Boolean) -> Unit) {
        BiometricPrompt.Builder(activity)
            .setTitle(title)
            .setAllowedAuthenticators(
                Authenticators.BIOMETRIC_WEAK or Authenticators.DEVICE_CREDENTIAL,
            )
            // Recognising a face is enough, without another tap.
            .setConfirmationRequired(false)
            .build()
            .authenticate(
                CancellationSignal(),
                activity.mainExecutor,
                // A wrong finger is not the end: Android keeps asking.
                object : BiometricPrompt.AuthenticationCallback() {
                    override fun onAuthenticationSucceeded(
                        result: BiometricPrompt.AuthenticationResult?,
                    ) = answer(true)

                    override fun onAuthenticationError(code: Int, message: CharSequence?) =
                        answer(false)
                },
            )
    }

    private fun askWithScreen(title: String, answer: (Boolean) -> Unit) {
        @Suppress("DEPRECATION")
        val screen = keyguard.createConfirmDeviceCredentialIntent(title, null)
        if (screen == null || onAnswer != null) {
            answer(false)
            return
        }
        try {
            onAnswer = answer
            @Suppress("DEPRECATION")
            activity.startActivityForResult(screen, REQUEST_CODE)
        } catch (e: ActivityNotFoundException) {
            onAnswer = null
            answer(false)
        }
    }

    private companion object {
        const val REQUEST_CODE = 4203
    }
}
