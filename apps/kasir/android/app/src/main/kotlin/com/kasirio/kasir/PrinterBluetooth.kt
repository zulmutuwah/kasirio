package com.kasirio.kasir

import android.Manifest
import android.annotation.SuppressLint
import android.app.Activity
import android.bluetooth.BluetoothAdapter
import android.bluetooth.BluetoothClass
import android.bluetooth.BluetoothDevice
import android.bluetooth.BluetoothManager
import android.bluetooth.BluetoothSocket
import android.content.Context
import android.content.pm.PackageManager
import android.os.Build
import android.os.SystemClock
import java.io.IOException
import java.util.UUID
import java.util.concurrent.CountDownLatch
import java.util.concurrent.Executors
import java.util.concurrent.TimeUnit

/**
 * Printer Bluetooth klasik yang sudah dipasangkan di pengaturan perangkat.
 *
 * Tidak mencari printer di sekitar, jadi tidak perlu izin lokasi maupun izin
 * pencarian.
 */
@SuppressLint("MissingPermission") // Diperiksa di [pastikanSiap].
class PrinterBluetooth(private val layar: Activity) : JalurPrinter {
    /** Menutup sambungan yang terlalu lama, karena Android tidak punya batas waktunya. */
    private val penjaga = Executors.newSingleThreadScheduledExecutor()

    @Volatile
    private var menunggu: CountDownLatch? = null

    override fun cari(): List<Map<String, String>> {
        val semua = pastikanSiap().bondedDevices.orEmpty()
            .filter { it.type != BluetoothDevice.DEVICE_TYPE_LE }
        // Yang mengaku printer lebih dulu. Yang lain tetap tampil, karena
        // banyak printer murah tidak mengaku.
        return semua
            .sortedWith(compareBy({ !printer(it) }, { it.name.orEmpty().lowercase() }))
            .map {
                mapOf(
                    "nama" to (it.name?.takeIf(String::isNotBlank) ?: it.address),
                    "alamat" to it.address,
                )
            }
    }

    override fun periksa(alamat: String) = pakai(alamat) { soket ->
        if (kertasHabis(soket, BATAS_JAWAB) == true) throw GagalCetak.kertasHabis()
    }

    override fun kirim(alamat: String, isi: ByteArray) = pakai(alamat) { soket ->
        val awal = kertasHabis(soket, BATAS_JAWAB)
        if (awal == true) throw GagalCetak.kertasHabis()
        var mulai = 0
        while (mulai < isi.size) {
            val panjang = minOf(POTONGAN, isi.size - mulai)
            tulis(soket, isi, mulai, panjang)
            mulai += panjang
        }
        if (awal == null) {
            // Sambungan yang langsung ditutup membuang yang masih di jalan, jadi
            // printer yang tidak bisa menjawab diberi waktu menerima sisanya.
            Thread.sleep(500L + minOf(isi.size / 10L, 3000L))
        } else if (kertasHabis(soket, BATAS_PASTIKAN) == true) {
            throw GagalCetak.kertasHabis()
        }
    }

    /** Hanya bertanya kalau belum diizinkan. Menunggu jawabannya. */
    fun mintaIzin() {
        if (diizinkan() || Build.VERSION.SDK_INT < Build.VERSION_CODES.S) return
        val jawaban = CountDownLatch(1)
        menunggu = jawaban
        layar.runOnUiThread {
            layar.requestPermissions(
                arrayOf(Manifest.permission.BLUETOOTH_CONNECT),
                KODE_IZIN,
            )
        }
        jawaban.await(BATAS_IZIN, TimeUnit.MILLISECONDS)
    }

    fun izinDijawab(kode: Int): Boolean {
        if (kode != KODE_IZIN) return false
        menunggu?.countDown()
        return true
    }

    fun tutup() {
        penjaga.shutdownNow()
    }

    private fun diizinkan() =
        Build.VERSION.SDK_INT < Build.VERSION_CODES.S ||
            layar.checkSelfPermission(Manifest.permission.BLUETOOTH_CONNECT) ==
            PackageManager.PERMISSION_GRANTED

    private fun pastikanSiap(): BluetoothAdapter {
        val adaptor = (layar.getSystemService(Context.BLUETOOTH_SERVICE) as? BluetoothManager)
            ?.adapter ?: throw GagalCetak.lain()
        if (!diizinkan()) throw GagalCetak.izinDitolak()
        if (!adaptor.isEnabled) throw GagalCetak.bluetoothMati()
        return adaptor
    }

    private fun printer(p: BluetoothDevice) =
        p.bluetoothClass?.majorDeviceClass == BluetoothClass.Device.Major.IMAGING

    private fun pakai(alamat: String, tugas: (BluetoothSocket) -> Unit) {
        val adaptor = pastikanSiap()
        val perangkat = adaptor.bondedDevices.orEmpty().find { it.address == alamat }
            ?: throw GagalCetak.putus()
        try {
            sambung(perangkat).use(tugas)
        } catch (e: IOException) {
            throw if (adaptor.isEnabled) GagalCetak.putus() else GagalCetak.bluetoothMati()
        }
    }

    /** Sebagian printer murah hanya mau sambungan tanpa sandi. */
    private fun sambung(perangkat: BluetoothDevice): BluetoothSocket {
        val mulai = SystemClock.elapsedRealtime()
        val soket = perangkat.createRfcommSocketToServiceRecord(PORTA_SERIAL)
        try {
            dibatasi(soket, BATAS_SAMBUNG) { soket.connect() }
            return soket
        } catch (e: IOException) {
            tutup(soket)
            // Kalau lama, printernya mati, jadi tidak perlu dicoba lagi.
            if (SystemClock.elapsedRealtime() - mulai > BATAS_SAMBUNG / 2) throw e
        }
        val lain = perangkat.createInsecureRfcommSocketToServiceRecord(PORTA_SERIAL)
        try {
            dibatasi(lain, BATAS_SAMBUNG) { lain.connect() }
            return lain
        } catch (e: IOException) {
            tutup(lain)
            throw e
        }
    }

    private fun tulis(soket: BluetoothSocket, isi: ByteArray, mulai: Int, panjang: Int) =
        dibatasi(soket, BATAS_MACET) {
            soket.outputStream.write(isi, mulai, panjang)
            soket.outputStream.flush()
        }

    /** Kosong kalau printernya tidak menjawab. */
    private fun kertasHabis(soket: BluetoothSocket, batas: Long): Boolean? {
        val masuk = soket.inputStream
        while (masuk.available() > 0) masuk.read()
        tulis(soket, TANYA_KERTAS, 0, TANYA_KERTAS.size)
        val sampai = SystemClock.elapsedRealtime() + batas
        while (SystemClock.elapsedRealtime() < sampai) {
            if (masuk.available() > 0) {
                val jawaban = masuk.read()
                if (jawaban and 0x93 == 0x12) return jawaban and 0x60 != 0
            } else {
                Thread.sleep(20)
            }
        }
        return null
    }

    private fun dibatasi(soket: BluetoothSocket, batas: Long, tugas: () -> Unit) {
        val penutup = penjaga.schedule({ tutup(soket) }, batas, TimeUnit.MILLISECONDS)
        try {
            tugas()
        } finally {
            penutup.cancel(false)
        }
    }

    private fun tutup(soket: BluetoothSocket) {
        try {
            soket.close()
        } catch (e: IOException) {
            // Memang mau ditutup.
        }
    }

    private companion object {
        /** Layanan serial yang dipakai semua printer struk Bluetooth klasik. */
        val PORTA_SERIAL: UUID = UUID.fromString("00001101-0000-1000-8000-00805F9B34FB")
        val TANYA_KERTAS = byteArrayOf(0x10, 0x04, 0x04)
        const val POTONGAN = 512
        const val KODE_IZIN = 7001
        const val BATAS_IZIN = 60_000L
        const val BATAS_SAMBUNG = 10_000L
        const val BATAS_MACET = 15_000L
        const val BATAS_JAWAB = 700L
        const val BATAS_PASTIKAN = 5_000L
    }
}
