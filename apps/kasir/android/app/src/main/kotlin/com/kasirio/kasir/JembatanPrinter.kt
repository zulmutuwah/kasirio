package com.kasirio.kasir

import android.app.Activity
import android.content.Intent
import android.net.Uri
import android.os.Handler
import android.os.Looper
import android.provider.Settings
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import java.util.concurrent.Executors

/** Kodenya sama dengan `SebabGagalCetak` di Dart. */
class GagalCetak(val kode: String) : Exception(kode) {
    companion object {
        fun putus() = GagalCetak("tidak_tersambung")
        fun kertasHabis() = GagalCetak("kertas_habis")
        fun bluetoothMati() = GagalCetak("bluetooth_mati")
        fun izinDitolak() = GagalCetak("izin_ditolak")
        fun lain() = GagalCetak("lain")
    }
}

/** Satu cara menyambung. Semuanya dipanggil dari utas latar. */
interface JalurPrinter {
    fun cari(): List<Map<String, String>>
    fun kirim(alamat: String, isi: ByteArray)
    fun periksa(alamat: String)
}

/**
 * Printer Bluetooth klasik dan USB untuk aplikasi.
 *
 * Pekerjaannya di utas latar, supaya printer yang lambat atau mati tidak
 * membuat layar macet.
 */
class JembatanPrinter(private val layar: Activity) : MethodChannel.MethodCallHandler {
    private val utama = Handler(Looper.getMainLooper())
    private val latar = Executors.newCachedThreadPool()
    private val bluetooth = PrinterBluetooth(layar)
    private val usb = PrinterUsb(layar)

    override fun onMethodCall(panggilan: MethodCall, hasil: MethodChannel.Result) {
        val diBluetooth = panggilan.argument<String>("jenis") == "bluetooth"
        val jalur: JalurPrinter = if (diBluetooth) bluetooth else usb
        val alamat = panggilan.argument<String>("alamat").orEmpty()
        when (panggilan.method) {
            // Izin Bluetooth hanya diminta dari layar printer, tidak pernah
            // saat mencetak nota.
            "cari" -> kerjakan(hasil) {
                if (diBluetooth) bluetooth.mintaIzin()
                jalur.cari()
            }
            "periksa" -> kerjakan(hasil) {
                if (diBluetooth) bluetooth.mintaIzin()
                jalur.periksa(alamat)
                null
            }
            "kirim" -> {
                val isi = panggilan.argument<ByteArray>("isi") ?: ByteArray(0)
                kerjakan(hasil) {
                    jalur.kirim(alamat, isi)
                    null
                }
            }
            "bukaPengaturan" -> bukaPengaturan(panggilan.argument<Boolean>("izin") == true, hasil)
            else -> hasil.notImplemented()
        }
    }

    fun izinDijawab(kode: Int) = bluetooth.izinDijawab(kode)

    fun tutup() {
        latar.shutdownNow()
        bluetooth.tutup()
    }

    private fun kerjakan(hasil: MethodChannel.Result, tugas: () -> Any?) {
        latar.execute {
            val jawab: () -> Unit = try {
                val isi = tugas();
                { hasil.success(isi) }
            } catch (e: GagalCetak) {
                { hasil.error(e.kode, null, null) }
            } catch (e: SecurityException) {
                // Izinnya dicabut selagi dipakai.
                { hasil.error("izin_ditolak", null, null) }
            } catch (e: Exception) {
                { hasil.error("lain", null, null) }
            }
            utama.post(jawab)
        }
    }

    private fun bukaPengaturan(izin: Boolean, hasil: MethodChannel.Result) {
        val tujuan = if (izin) {
            Intent(
                Settings.ACTION_APPLICATION_DETAILS_SETTINGS,
                Uri.fromParts("package", layar.packageName, null),
            )
        } else {
            Intent(Settings.ACTION_BLUETOOTH_SETTINGS)
        }
        try {
            layar.startActivity(tujuan)
            hasil.success(null)
        } catch (e: Exception) {
            hasil.error("lain", null, null)
        }
    }
}
