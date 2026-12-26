package com.kasirio.kasir

import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            "com.kasirio.kasir/penyimpanan",
        ).setMethodCallHandler { panggilan, hasil ->
            when (panggilan.method) {
                "folderData" -> hasil.success(noBackupFilesDir.absolutePath)
                else -> hasil.notImplemented()
            }
        }
    }
}
