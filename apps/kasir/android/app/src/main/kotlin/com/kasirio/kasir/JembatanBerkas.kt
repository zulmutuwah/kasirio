package com.kasirio.kasir

import android.app.Activity
import android.content.Intent
import android.net.Uri
import android.os.Handler
import android.os.Looper
import android.provider.DocumentsContract
import android.provider.Settings
import android.system.ErrnoException
import android.system.OsConstants
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import java.io.File
import java.io.FileOutputStream
import java.io.IOException
import java.io.InputStream
import java.io.OutputStream
import java.util.concurrent.Executors

/**
 * Memilih dan menyimpan satu file lewat jendela file milik Android.
 *
 * Tidak butuh izin penyimpanan, karena hanya file yang dipilih pemilik yang
 * bisa dibaca atau ditulis. Isinya disalin sepotong-sepotong di utas latar.
 */
class JembatanBerkas(private val layar: Activity) : MethodChannel.MethodCallHandler {
    private class Tunggu(val hasil: MethodChannel.Result, val file: File)

    private val utama = Handler(Looper.getMainLooper())
    private val latar = Executors.newSingleThreadExecutor()
    private var pilih: Tunggu? = null
    private var simpan: Tunggu? = null

    override fun onMethodCall(panggilan: MethodCall, hasil: MethodChannel.Result) {
        val file = File(panggilan.argument<String>("file").orEmpty())
        when (panggilan.method) {
            "pilih" -> buka(
                Intent(Intent.ACTION_OPEN_DOCUMENT)
                    .addCategory(Intent.CATEGORY_OPENABLE)
                    // Akhiran file cadangan tidak dikenal Android, jadi
                    // jenisnya tidak disaring.
                    .setType("*/*"),
                KODE_PILIH,
                hasil,
            ) { pilih = Tunggu(hasil, file) }
            "simpan" -> buka(
                Intent(Intent.ACTION_CREATE_DOCUMENT)
                    .addCategory(Intent.CATEGORY_OPENABLE)
                    .setType("application/octet-stream")
                    .putExtra(Intent.EXTRA_TITLE, panggilan.argument<String>("nama")),
                KODE_SIMPAN,
                hasil,
            ) { simpan = Tunggu(hasil, file) }
            else -> hasil.notImplemented()
        }
    }

    private fun buka(
        tujuan: Intent,
        kode: Int,
        hasil: MethodChannel.Result,
        catat: () -> Unit,
    ) {
        if (pilih != null || simpan != null) {
            hasil.error("sibuk", null, null)
            return
        }
        try {
            catat()
            layar.startActivityForResult(tujuan, kode)
        } catch (e: Exception) {
            pilih = null
            simpan = null
            hasil.error("lain", null, null)
        }
    }

    /** Hasil `true` kalau filenya tersalin, `false` kalau dibatalkan. */
    fun dijawab(kode: Int, jawab: Int, data: Intent?): Boolean {
        val tunggu = when (kode) {
            KODE_PILIH -> pilih.also { pilih = null }
            KODE_SIMPAN -> simpan.also { simpan = null }
            else -> return false
        } ?: return true
        val alamat = data?.data
        if (jawab != Activity.RESULT_OK || alamat == null) {
            tunggu.hasil.success(false)
            return true
        }
        val isi = layar.contentResolver
        latar.execute {
            val balas: () -> Unit = try {
                if (kode == KODE_PILIH) {
                    val masuk = isi.openInputStream(alamat) ?: throw IOException()
                    salin(masuk, FileOutputStream(tunggu.file))
                } else {
                    // "wt" mengosongkan file lama yang ditimpa.
                    val keluar = isi.openOutputStream(alamat, "wt") ?: throw IOException()
                    salin(tunggu.file.inputStream(), keluar)
                }
                { tunggu.hasil.success(true) }
            } catch (e: Exception) {
                if (kode == KODE_SIMPAN) buang(alamat) else tunggu.file.delete()
                val sebab = if (penuh(e)) "penuh" else "lain";
                { tunggu.hasil.error(sebab, null, null) }
            }
            utama.post(balas)
        }
        return true
    }

    fun tutup() {
        latar.shutdown()
        pilih = null
        simpan = null
    }

    private fun salin(masuk: InputStream, keluar: OutputStream) {
        masuk.use { dari ->
            keluar.use { ke ->
                dari.copyTo(ke, 64 * 1024)
                ke.flush()
            }
        }
    }

    /** Yang setengah jadi tidak boleh terlihat seperti cadangan. */
    private fun buang(alamat: Uri) {
        try {
            DocumentsContract.deleteDocument(layar.contentResolver, alamat)
        } catch (e: Exception) {
            // Tidak semua tempat penyimpanan bisa menghapus.
        }
    }

    private fun penuh(salah: Throwable?): Boolean {
        var sebab = salah
        while (sebab != null) {
            if (sebab is ErrnoException && sebab.errno == OsConstants.ENOSPC) return true
            sebab = sebab.cause
        }
        return false
    }

    private companion object {
        const val KODE_PILIH = 7401
        const val KODE_SIMPAN = 7402
    }
}

/** Ruang di tempat data aplikasi, dalam byte. */
fun ruangPerangkat(layar: Activity): Map<String, Long> {
    val folder = layar.noBackupFilesDir
    return mapOf("bebas" to folder.usableSpace, "semua" to folder.totalSpace)
}

fun bukaPengaturanPenyimpanan(layar: Activity, hasil: MethodChannel.Result) {
    try {
        layar.startActivity(Intent(Settings.ACTION_INTERNAL_STORAGE_SETTINGS))
        hasil.success(null)
    } catch (e: Exception) {
        hasil.error("lain", null, null)
    }
}
