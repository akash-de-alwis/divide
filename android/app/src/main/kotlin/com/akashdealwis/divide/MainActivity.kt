package com.akashdealwis.divide

import android.content.Intent
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine

class MainActivity : FlutterActivity() {
    private var updateInstaller: UpdateInstaller? = null
    private var screenSpeed: ScreenSpeed? = null
    private var backupFiles: BackupFiles? = null
    private var phoneLock: PhoneLock? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        val messenger = flutterEngine.dartExecutor.binaryMessenger
        updateInstaller = UpdateInstaller(this, messenger)
        screenSpeed = ScreenSpeed(this, messenger)
        backupFiles = BackupFiles(this, messenger)
        phoneLock = PhoneLock(this, messenger)
    }

    override fun cleanUpFlutterEngine(flutterEngine: FlutterEngine) {
        screenSpeed?.dispose()
        screenSpeed = null
        super.cleanUpFlutterEngine(flutterEngine)
    }

    /** Runs at the start and each time the app returns from the background. */
    override fun onResume() {
        super.onResume()
        screenSpeed?.request()
    }

    @Deprecated("Deprecated in Java")
    override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?) {
        @Suppress("DEPRECATION")
        super.onActivityResult(requestCode, resultCode, data)
        updateInstaller?.onActivityResult(requestCode)
        backupFiles?.onActivityResult(requestCode, resultCode, data)
        phoneLock?.onActivityResult(requestCode, resultCode)
    }
}
