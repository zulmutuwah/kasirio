package com.kasirio.kasir

import android.app.Activity
import android.app.PendingIntent
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.content.IntentFilter
import android.hardware.usb.UsbConstants
import android.hardware.usb.UsbDevice
import android.hardware.usb.UsbDeviceConnection
import android.hardware.usb.UsbEndpoint
import android.hardware.usb.UsbInterface
import android.hardware.usb.UsbManager
import android.os.Build
import java.util.concurrent.CountDownLatch
import java.util.concurrent.TimeUnit

/** Printer yang tercolok langsung lewat kabel USB. */
class PrinterUsb(private val layar: Activity) : JalurPrinter {
    private val usb get() = layar.getSystemService(Context.USB_SERVICE) as? UsbManager

    override fun cari(): List<Map<String, String>> =
        usb?.deviceList?.values.orEmpty().filter { jalurCetak(it) != null }.map {
            val nama = listOfNotNull(it.manufacturerName, it.productName)
                .map(String::trim).filter(String::isNotEmpty).joinToString(" ")
            mapOf(
                "nama" to nama.ifEmpty { "Printer USB" },
                "alamat" to alamat(it),
            )
        }.distinctBy { it["alamat"] }

    override fun periksa(alamat: String) = pakai(alamat) { sambungan, antarmuka, _ ->
        if (kertasHabis(sambungan, antarmuka)) throw GagalCetak.kertasHabis()
    }

    override fun kirim(alamat: String, isi: ByteArray) =
        pakai(alamat) { sambungan, antarmuka, keluar ->
            if (kertasHabis(sambungan, antarmuka)) throw GagalCetak.kertasHabis()
            var mulai = 0
            while (mulai < isi.size) {
                val terkirim = sambungan.bulkTransfer(
                    keluar,
                    isi,
                    mulai,
                    minOf(POTONGAN, isi.size - mulai),
                    BATAS_MACET,
                )
                if (terkirim <= 0) {
                    // Kertas habis di tengah membuat printer berhenti menerima.
                    throw if (kertasHabis(sambungan, antarmuka)) {
                        GagalCetak.kertasHabis()
                    } else {
                        GagalCetak.putus()
                    }
                }
                mulai += terkirim
            }
            if (kertasHabis(sambungan, antarmuka)) throw GagalCetak.kertasHabis()
        }

    /** Nama perangkatnya berganti setiap dicolok, jadi memakai nomor pabriknya. */
    private fun alamat(p: UsbDevice) = "%04x:%04x".format(p.vendorId, p.productId)

    private fun jalurCetak(p: UsbDevice): Pair<UsbInterface, UsbEndpoint>? {
        for (i in 0 until p.interfaceCount) {
            val antarmuka = p.getInterface(i)
            if (antarmuka.interfaceClass != UsbConstants.USB_CLASS_PRINTER) continue
            for (j in 0 until antarmuka.endpointCount) {
                val ujung = antarmuka.getEndpoint(j)
                if (ujung.type == UsbConstants.USB_ENDPOINT_XFER_BULK &&
                    ujung.direction == UsbConstants.USB_DIR_OUT
                ) {
                    return antarmuka to ujung
                }
            }
        }
        return null
    }

    private fun pakai(
        alamat: String,
        tugas: (UsbDeviceConnection, UsbInterface, UsbEndpoint) -> Unit,
    ) {
        val pengatur = usb ?: throw GagalCetak.lain()
        val perangkat = pengatur.deviceList.values.find { alamat(it) == alamat }
            ?: throw GagalCetak.putus()
        val (antarmuka, keluar) = jalurCetak(perangkat) ?: throw GagalCetak.putus()
        if (!pengatur.hasPermission(perangkat)) mintaIzin(pengatur, perangkat)
        val sambungan = pengatur.openDevice(perangkat) ?: throw GagalCetak.putus()
        try {
            if (!sambungan.claimInterface(antarmuka, true)) throw GagalCetak.putus()
            tugas(sambungan, antarmuka, keluar)
            sambungan.releaseInterface(antarmuka)
        } finally {
            sambungan.close()
        }
    }

    /** Android melupakan izin USB setiap kabelnya dicabut, jadi ditanya lagi. */
    private fun mintaIzin(pengatur: UsbManager, perangkat: UsbDevice) {
        val jawaban = CountDownLatch(1)
        val penerima = object : BroadcastReceiver() {
            override fun onReceive(konteks: Context, kabar: Intent) = jawaban.countDown()
        }
        val saringan = IntentFilter(KABAR_IZIN)
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
            layar.registerReceiver(penerima, saringan, Context.RECEIVER_NOT_EXPORTED)
        } else {
            layar.registerReceiver(penerima, saringan)
        }
        try {
            // Isinya tidak dibaca, jadi tidak perlu bisa diubah.
            val kabar = PendingIntent.getBroadcast(
                layar,
                0,
                Intent(KABAR_IZIN).setPackage(layar.packageName),
                PendingIntent.FLAG_IMMUTABLE,
            )
            pengatur.requestPermission(perangkat, kabar)
            jawaban.await(BATAS_IZIN, TimeUnit.MILLISECONDS)
        } finally {
            layar.unregisterReceiver(penerima)
        }
        if (!pengatur.hasPermission(perangkat)) throw GagalCetak.izinDitolak()
    }

    /** Pertanyaan baku printer USB. Yang tidak menjawab dianggap ada kertasnya. */
    private fun kertasHabis(sambungan: UsbDeviceConnection, antarmuka: UsbInterface): Boolean {
        val jawaban = ByteArray(1)
        val panjang = sambungan.controlTransfer(0xA1, 1, 0, antarmuka.id shl 8, jawaban, 1, 700)
        return panjang == 1 && jawaban[0].toInt() and 0x20 != 0
    }

    private companion object {
        const val KABAR_IZIN = "com.kasirio.kasir.IZIN_PRINTER_USB"
        const val POTONGAN = 4096
        const val BATAS_MACET = 15_000
        const val BATAS_IZIN = 60_000L
    }
}
