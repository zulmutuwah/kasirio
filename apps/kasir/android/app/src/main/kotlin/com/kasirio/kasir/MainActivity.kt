package com.kasirio.kasir

import android.content.Intent
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private var printer: JembatanPrinter? = null
    private var berkas: JembatanBerkas? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            "com.kasirio.kasir/penyimpanan",
        ).setMethodCallHandler { panggilan, hasil ->
            when (panggilan.method) {
                "folderData" -> hasil.success(noBackupFilesDir.absolutePath)
                "ruang" -> hasil.success(ruangPerangkat(this))
                "bukaPengaturan" -> bukaPengaturanPenyimpanan(this, hasil)
                else -> hasil.notImplemented()
            }
        }
        val jembatan = JembatanPrinter(this)
        printer = jembatan
        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            "com.kasirio.kasir/printer",
        ).setMethodCallHandler(jembatan)
        val jembatanBerkas = JembatanBerkas(this)
        berkas = jembatanBerkas
        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            "com.kasirio.kasir/berkas",
        ).setMethodCallHandler(jembatanBerkas)
    }

    @Deprecated("Deprecated in Java")
    override fun onActivityResult(kode: Int, jawab: Int, data: Intent?) {
        if (berkas?.dijawab(kode, jawab, data) == true) return
        super.onActivityResult(kode, jawab, data)
    }

    override fun cleanUpFlutterEngine(flutterEngine: FlutterEngine) {
        printer?.tutup()
        printer = null
        berkas?.tutup()
        berkas = null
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
