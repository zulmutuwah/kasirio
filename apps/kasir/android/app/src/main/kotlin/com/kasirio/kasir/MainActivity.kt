package com.kasirio.kasir

import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private var printer: JembatanPrinter? = null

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
        val jembatan = JembatanPrinter(this)
        printer = jembatan
        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            "com.kasirio.kasir/printer",
        ).setMethodCallHandler(jembatan)
    }

    override fun cleanUpFlutterEngine(flutterEngine: FlutterEngine) {
        printer?.tutup()
        printer = null
        super.cleanUpFlutterEngine(flutterEngine)
    }

    override fun onRequestPermissionsResult(
        kode: Int,
        izin: Array<out String>,
        hasil: IntArray,
    ) {
        if (printer?.izinDijawab(kode) == true) return
        super.onRequestPermissionsResult(kode, izin, hasil)
    }
}
