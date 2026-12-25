package com.akashdealwis.divide

import android.app.Activity
import android.content.Context
import android.hardware.display.DisplayManager
import android.os.Build
import android.os.Handler
import android.os.Looper
import android.view.Display
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodChannel

/** Asks for the fastest screen refresh rate up to 144Hz and tells Flutter what it got. */
class ScreenSpeed(private val activity: Activity, messenger: BinaryMessenger) :
    DisplayManager.DisplayListener {
    private val channel = MethodChannel(messenger, "com.akashdealwis.divide/screen")
    private val displays =
        activity.getSystemService(Context.DISPLAY_SERVICE) as DisplayManager
    private var reported: Map<String, Double>? = null

    init {
        channel.setMethodCallHandler { call, result ->
            if (call.method == "speed") result.success(speed()) else result.notImplemented()
        }
        displays.registerDisplayListener(this, Handler(Looper.getMainLooper()))
    }

    fun dispose() {
        displays.unregisterDisplayListener(this)
        channel.setMethodCallHandler(null)
    }

    /** Safe to repeat: the window is only touched when something has changed. */
    fun request() {
        val fastest = fastestMode() ?: return
        val window = activity.window
        if (window.attributes.preferredDisplayModeId != fastest.modeId) {
            window.attributes = window.attributes.apply { preferredDisplayModeId = fastest.modeId }
        }
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.VANILLA_ICE_CREAM) {
            // Otherwise Android may slow the screen down to save power.
            window.isFrameRatePowerSavingsBalanced = false
        }
        report()
    }

    override fun onDisplayChanged(displayId: Int) {
        if (displayId == screen()?.displayId) request()
    }

    override fun onDisplayAdded(displayId: Int) = Unit

    override fun onDisplayRemoved(displayId: Int) = Unit

    private fun report() {
        val now = speed()
        if (now == null || now == reported) return
        reported = now
        channel.invokeMethod("changed", now)
    }

    private fun speed(): Map<String, Double>? {
        val now = screen()?.refreshRate ?: return null
        val highest = fastestMode()?.refreshRate ?: now
        return mapOf("now" to now.toDouble(), "highest" to highest.toDouble())
    }

    private fun screen(): Display? = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.R) {
        activity.display
    } else {
        @Suppress("DEPRECATION")
        activity.windowManager.defaultDisplay
    }

    /** At the resolution in use now, because changing that would blink. */
    private fun fastestMode(): Display.Mode? {
        val screen = screen() ?: return null
        val current = screen.mode
        val modes = screen.supportedModes.filter {
            it.physicalWidth == current.physicalWidth && it.physicalHeight == current.physicalHeight
        }
        return modes.filter { it.refreshRate < HIGHEST + 1 }.maxByOrNull { it.refreshRate }
    }

    private companion object {
        const val HIGHEST = 144f
    }
}
