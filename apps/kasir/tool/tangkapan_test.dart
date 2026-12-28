// Membuat tangkapan layar untuk PR:
//   flutter test tool/tangkapan_test.dart
// Hasilnya ada di build/tangkapan.
import 'dart:async';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:drift/drift.dart' show Value;
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:inti_dart/inti_dart.dart';
import 'package:kasir/aplikasi/penyedia.dart';
import 'package:kasir/aplikasi/penyedia_cadangan.dart';
import 'package:kasir/data/cadangan/berkas_cadangan.dart';
import 'package:kasir/data/cadangan/ruang_nota.dart';
import 'package:kasir/data/simpanan/simpanan_kategori.dart';
import 'package:kasir/data/simpanan/simpanan_shift.dart';
import 'package:kasir/perangkat/berkas.dart';
import 'package:kasir/data/tabel/stok.dart';
import 'package:kasir/data/data_kasirio.dart';
import 'package:kasir/data/setelan_kasir.dart';
import 'package:kasir/data/simpanan/simpanan_pengaturan.dart';
import 'package:kasir/data/simpanan/simpanan_potongan.dart';
import 'package:kasir/data/tabel/pembayaran.dart';
import 'package:kasir/data/tabel/umum.dart';
import 'package:kasir/fitur/kasir/bagian/daftar_barang.dart';
import 'package:kasir/data/simpanan/simpanan_printer.dart';
import 'package:kasir/data/tabel/printer.dart';
import 'package:kasir/fitur/struk/layar_rincian_nota.dart';
import 'package:kasir/perangkat/printer.dart';
import 'package:kasir/fitur/pelanggan/layar_pelanggan.dart';
import 'package:kasir/fitur/potongan/layar_potongan.dart';
import 'package:kasir/perangkat/kamera_ponsel.dart';
import 'package:kasir/tampilan/tampilan.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:material_ui/material_ui.dart';

import '../test/alat.dart';
import '../test/alat_aplikasi.dart';
import '../test/data/alat_barang.dart';
import '../test/fitur/barang/alat_layar_barang.dart';
import '../test/fitur/cadangan/alat_layar_cadangan.dart';
import '../test/data/alat_data.dart';
import '../test/data/alat_jualan.dart';
import '../test/data/alat_nota.dart';
import '../test/perangkat/kamera_uji.dart';
import '../test/struk/alat_struk.dart';

void main() {
  setUpAll(() async {
    await muatHuruf();
    // Pengganti huruf mesin ketik di struk, kalau komputernya punya.
    final struk = File('C:/Windows/Fonts/consola.ttf');
    if (struk.existsSync()) {
      final isi = await struk.readAsBytes();
      await (FontLoader(
        'monospace',
      )..addFont(Future.value(ByteData.sublistView(isi)))).load();
    }
  });

  Future<void> simpan(WidgetTester tester, String nama) async {
    await tester.pumpAndSettle();
    final kotak = tester.renderObject<RenderRepaintBoundary>(
      find.byKey(const ValueKey('tangkapan')),
    );
    await tester.runAsync(() async {
      final gambar = await kotak.toImage(pixelRatio: 2);
      final isi = await gambar.toByteData(format: ui.ImageByteFormat.png);
      final berkas = File('build/tangkapan/$nama.png');
      await berkas.parent.create(recursive: true);
      await berkas.writeAsBytes(isi!.buffer.asUint8List());
    });
  }

  Widget bingkai(Widget aplikasi) =>
      RepaintBoundary(key: const ValueKey('tangkapan'), child: aplikasi);

  for (final (nama, ukuran) in [
    ('hp', const Size(360, 780)),
    ('lebar', const Size(1366, 768)),
  ]) {
    testWidgets('PIN pemilik $nama', (tester) async {
      aturLayar(tester, ukuran);
      final uji = await AplikasiUji.buka(tester, bingkai: bingkai);
      Future<void> potret(String layar) => simpan(tester, 'pin/$layar-$nama');

      await uji.isiToko();
      await potret('01-toko-siap');
      await uji.kabarHilang();
      await uji.ke('Pengaturan');
      await uji.ketuk('Metode Modal');
      await uji.ketuk('Barang lama dulu');
      await uji.ketuk('Pakai Barang lama dulu');
      await potret('02-tanpa-pin');
      await tester.tap(find.byTooltip('Tutup'));
      await tester.pumpAndSettle();
      await uji.kembali();
      await uji.ketuk('Staf');
      await uji.ketuk('Tambah staf');
      await uji.ketikPin('2580');
      await potret('03-buat-pin');
      await uji.ketuk('Lanjut');
      await potret('04-ulangi-pin');
      await uji.ketikPin('2580');
      await uji.ketuk('Simpan PIN');
      await tester.tap(find.byTooltip('Tutup'));
      await tester.pumpAndSettle();
      await uji.kabarHilang();
      await uji.kembali();
      await uji.ketuk('Profil dan PIN');
      await potret('05-profil');
      await uji.ketuk('Lupa PIN');
      await potret('06-pemilik-masih-masuk');
      await uji.ketuk('Kembali');
      await uji.ketuk('Ganti kasir');
      await uji.ketuk('Kasir Utama');
      await uji.ketuk('Lupa PIN');
      await potret('07-tanpa-staf');
      await uji.ketuk('Jualan sebagai kasir');
      await potret('08-jualan-sebagai-kasir');
      await uji.kabarHilang();
      await uji.ke('Pengaturan');
      await uji.gantiKasir();
      await uji.ketuk('Kasir Utama');
      await uji.ketuk('Lupa PIN');
      await potret('09-ada-staf');
      await uji.tutup();
    });

    testWidgets('menu dan staf $nama', (tester) async {
      aturLayar(tester, ukuran);
      final uji = await AplikasiUji.buka(tester, bingkai: bingkai);
      Future<void> potret(String layar) => simpan(tester, '$layar-$nama');

      await uji.siap();
      await potret('1-pengaturan');
      await uji.bukaMenu();
      await potret('2-menu');
      await uji.ketuk('Pusat Bantuan');
      await potret('3-bantuan');
      await uji.ke('Pengaturan');
      await uji.ketuk('Toko', di: find.byType(Baris));
      await potret('4-toko');
      await uji.kembali();
      await uji.ketuk('Staf');
      await uji.tambahStaf('Sari Rahmawati', pin: '7391');
      await uji.tambahStaf('Dimas', tugas: 'Admin stok');
      await uji.kabarHilang();
      await potret('5-staf');
      await uji.ketuk('Tambah staf');
      await uji.isi('Nama', 'dimas');
      await uji.ketuk('Simpan', di: uji.dialog);
      await potret('6-tambah-staf');
      await tester.tap(find.byTooltip('Tutup'));
      await tester.pumpAndSettle();
      await uji.kembali();
      await uji.ketuk('Profil dan PIN');
      await potret('7-profil');
      await uji.ketuk('Ganti kasir');
      await potret('8-ganti-kasir');
      await uji.ketuk('Sari Rahmawati');
      for (var i = 0; i < 3; i++) {
        await uji.ketikPin('0000');
        await uji.ketuk('Masuk');
      }
      await potret('9-pin-salah');
      await uji.ketikPin('7391');
      await uji.ketuk('Masuk');
      await potret('10-sebagai-kasir');
      await uji.tutup();
    });

    testWidgets('barang dan stok $nama', (tester) async {
      aturLayar(tester, ukuran);
      final uji = await LayarUji.buka(tester, bingkai: bingkai);
      final toko = uji.toko;
      Future<void> potret(String layar) =>
          simpan(tester, 'barang-stok/$layar-$nama');

      final kategori = <String, String>{};
      for (final k in ['Sembako', 'Minuman', 'Jasa']) {
        kategori[k] = await uji.kerjakan(
          SimpananKategori(uji.data).tambah(toko.tempat, toko.pemilik, k),
        );
      }
      final gula = await uji.barang(
        'Gula Pasir 1 Kg',
        hargaBeli: 15500,
        hargaJual: 18000,
        stok: 20000,
        minimum: 10000,
        kategoriId: kategori['Sembako'],
      );
      await uji.barang(
        'Minyak Goreng 2 Liter',
        hargaBeli: 34000,
        hargaJual: 38500,
        stok: 3000,
        minimum: 6000,
        kategoriId: kategori['Sembako'],
      );
      await uji.barang(
        'Air Mineral 600 ml',
        hargaBeli: 2600,
        hargaJual: 4000,
        kategoriId: kategori['Minuman'],
      );
      await uji.barang(
        'Teh Botol',
        hargaBeli: 3800,
        hargaJual: 5000,
        stok: 48000,
        kategoriId: kategori['Minuman'],
      );
      await uji.barang(
        'Fotokopi',
        hargaBeli: 150,
        hargaJual: 500,
        dihitung: false,
        kategoriId: kategori['Jasa'],
      );
      uji.aplikasi.maju(const Duration(days: 3));
      await uji.kerjakan(toko.datang(gula, 24000, 16000));
      uji.aplikasi.maju(const Duration(hours: 2));
      await uji.kerjakan(
        toko.stokToko.kurangi(
          toko.tempat,
          toko.pemilik,
          gula,
          jumlah: Jumlah.utuh(6),
          alasan: AlasanStok.dipakaiSendiri,
        ),
      );
      uji.aplikasi.maju(const Duration(hours: 1));
      await uji.kerjakan(
        toko.stokToko.kurangi(
          toko.tempat,
          toko.pemilik,
          gula,
          jumlah: Jumlah.utuh(1),
          alasan: AlasanStok.rusak,
          catatan: 'Bungkusnya sobek',
        ),
      );

      await uji.aplikasi.bukaMenu();
      await potret('1-menu');
      await uji.ketuk('Manajemen');
      await potret('2-manajemen');
      await uji.ketuk('Barang dan Jasa');
      await potret('3-barang');
      await uji.ketuk('Urut: nama');
      await potret('4-saring');
      await uji.ketuk('Lihat barang');
      await uji.ketuk('Gula Pasir 1 Kg');
      await potret('5-rincian');
      await tester.drag(find.byType(CustomScrollView), const Offset(0, -420));
      await potret('6-rincian-stok');
      await tester.ensureVisible(find.text('Ubah harga').first);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Ubah harga').first);
      await potret('7-harga-beli');
      await tester.tap(find.byTooltip('Tutup'));
      await tester.pumpAndSettle();
      await uji.ketuk('Riwayat stok');
      await potret('8-riwayat');
      await uji.kembali();
      await uji.ketuk('Tambah barang');
      await potret('9-tambah');
      await uji.isi('Nama barang', 'Kopi Bubuk');
      await uji.ketuk('Tanpa kategori');
      await potret('10-kategori-dropdown');
      await uji.ketuk('Minuman');
      await uji.isi('Harga beli per Pcs', '12000');
      await uji.isi('Untung dari modal (boleh kosong)', '20');
      await uji.ketuk('Isian lain');
      await tester.ensureVisible(find.text('Harga beli per Pcs'));
      await potret('11-harga');
      await uji.kembali();
      await uji.ketuk('Buang perubahan');
      await uji.kembali();
      await uji.ketuk('Kategori Barang');
      await potret('12-kategori');
      await uji.kembali();
      await uji.ketuk('Manajemen Stok');
      await potret('13-stok');
      await uji.ketuk('Minyak Goreng 2 Liter');
      await uji.isi('Jumlah', '12');
      await uji.ketuk('Simpan', di: uji.dialog);
      await potret('14-barang-datang');
      await uji.ketuk('Samakan');
      await uji.isi('Hitungan di rak', '2');
      await potret('15-samakan');
      await tester.tap(find.byTooltip('Tutup'));
      await tester.pumpAndSettle();
      await uji.kembali();
      await uji.menu('Pengaturan');
      await uji.ketuk('Metode Modal');
      await uji.ketuk('Barang lama dulu');
      await potret('16-metode-modal');
      await uji.kembali();
      await uji.sebagai('Sari Rahmawati');
      await uji.manajemen('Barang dan Jasa');
      await uji.ketuk('Gula Pasir 1 Kg');
      await potret('17-rincian-kasir');
      await uji.tutup();
    });

    testWidgets('bayar $nama', (tester) async {
      aturLayar(tester, ukuran);
      final uji = await AplikasiUji.buka(tester, bingkai: bingkai);
      Future<void> potret(String layar) => simpan(tester, 'bayar/$layar-$nama');
      Future<void> bayar() async {
        await uji.ketuk('Beras Pandan Wangi 5 kg');
        await uji.ketuk('Kopi Sachet');
        if (nama == 'hp') await uji.ketuk('Lanjut');
        await uji.ketuk('Bayar');
      }

      await uji.siap(halaman: 'Transaksi Kasir');
      await _isiToko(uji.data);
      await tester.pumpAndSettle();
      await bayar();
      await potret('1-tunai');
      await uji.ketuk('100.000');
      await potret('2-kembalian');
      await uji.ketuk('Selesaikan');
      await potret('3-selesai');
      await uji.ketuk('Transaksi baru');

      await bayar();
      await uji.ketuk('QRIS');
      await potret('4-qris');
      await uji.ketuk('Bagi dua');
      for (final angka in ['5', '0', '000']) {
        await uji.ketuk(angka, di: find.byType(PapanAngka));
      }
      await potret('5-bagi-dua');
      await uji.ketuk('Kasbon');
      await uji.ketuk('Pilih pelanggan');
      await uji.ketuk('Bu Rina', di: uji.dialog);
      await uji.ketuk('Tanpa batas');
      await uji.ketuk('7 hari');
      for (final angka in ['2', '0', '000']) {
        await uji.ketuk(angka, di: find.byType(PapanAngka));
      }
      await tester.drag(
        find.byType(SingleChildScrollView).last,
        const Offset(0, 600),
      );
      await potret('6-kasbon');
      await uji.ketuk('Selesaikan');
      await potret('7-selesai-kasbon');
      await uji.ketuk('Transaksi baru');

      await uji.ke('Pengaturan');
      await uji.ketuk('Pembayaran');
      await uji.ketuk('Rp\u00a0500');
      await potret('8-pengaturan');
      await uji.ketuk('QRIS');
      await uji.isi('Potongan bank (%)', '0,7');
      await potret('9-cara-bayar');
      await uji.ketuk('Simpan', di: uji.dialog);
      await uji.kabarHilang();
      await uji.kembali();
      await uji.ketuk('Transaksi');
      await tester.ensureVisible(find.text('Nomor urut struk'));
      await potret('10-nomor-urut');
      await uji.tutup();
    });

    testWidgets('pesanan $nama', (tester) async {
      aturLayar(tester, ukuran);
      final uji = await AplikasiUji.buka(tester, bingkai: bingkai);
      Future<void> potret(String layar) =>
          simpan(tester, 'pesanan/$layar-$nama');
      Future<void> isi(List<String> barang) async {
        for (final b in barang) {
          await uji.ketuk(b, di: find.byType(DaftarBarangKasir));
        }
        if (nama == 'hp') await uji.ketuk('Lanjut');
      }

      Future<void> tahan(String sebutan, String meja) async {
        await uji.isi('Nama pesanan (boleh kosong)', sebutan);
        await uji.isi('Nomor meja (boleh kosong)', meja);
        await uji.ketuk('Tahan', di: uji.dialog);
        await uji.kabarHilang();
      }

      Future<void> daftar() async {
        await tester.tap(find.byIcon(Icons.receipt_long_outlined));
        await tester.pumpAndSettle();
      }

      await uji.siap(halaman: 'Transaksi Kasir');
      final toko = await _isiToko(uji.data);
      await SimpananPengaturan(uji.data)
          .simpan(toko.tempat, toko.pemilik, SetelanKasir.nomorMeja, true);
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Tutup panduan'));
      await tester.pumpAndSettle();
      const teh = 'Teh Botol 350 ml';
      const kopi = 'Kopi Sachet';
      await isi([teh, teh, kopi]);
      await uji.ketuk('Tahan');
      await potret('1-tahan');
      await tahan('Bu Rina', '5');
      uji.maju(const Duration(minutes: 12));
      await isi([kopi, 'Sampo Botol']);
      await uji.ketuk('Tahan');
      await tahan('Pak Budi', '');
      uji.maju(const Duration(minutes: 3));
      await uji.ketuk('Gula Pasir', di: find.byType(DaftarBarangKasir));
      await uji.ketuk('1½');
      await uji.ketuk('Tambahkan', di: uji.dialog);
      await potret('2-kasir');
      await daftar();
      await potret('3-daftar');
      await uji.ketuk('Bu Rina');
      await potret('4-rincian');
      await uji.ketuk('Gabung dengan pesanan lain');
      await uji.ketuk('Pak Budi', di: uji.dialog);
      await potret('5-pilih-gabung');
      await uji.ketuk('Lanjut', di: uji.dialog);
      await potret('6-setuju-gabung');
      await tester.tap(find.byTooltip('Tutup'));
      await tester.pumpAndSettle();
      await uji.ketuk('Bu Rina');
      await uji.ketuk('Buka pesanan');
      await potret('7-dibuka');
      await uji.kabarHilang();
      await uji.ketuk('Pisah nota');
      await tester.tap(find.byTooltip('Tambah $teh'));
      await potret('8-pisah');
      await uji.ketuk('Bayar yang dipilih');
      await potret('9-bayar-yang-dipisah');
      await uji.tutup();
    });

    testWidgets('struk $nama', (tester) async {
      aturLayar(tester, ukuran);
      final uji = await AplikasiUji.buka(tester, bingkai: bingkai);
      Future<void> potret(String layar) => simpan(tester, 'struk/$layar-$nama');
      await uji.siap(halaman: 'Transaksi Kasir');
      final toko = await _isiToko(uji.data);
      final bluetooth = PrinterCariUji()
        ..ditemukan = [
          (nama: 'Printer Struk 58', alamat: '00:11:22:33:44:55'),
          (nama: 'Speaker', alamat: '00:11:22:33:44:66'),
        ];
      uji.ganti = [
        penyediaJalurPrinter.overrideWithValue({
          Sambungan.bluetooth: bluetooth,
          Sambungan.usb: PrinterCariUji(),
          Sambungan.jaringan: PrinterUji(),
        }),
      ];
      await uji.bukaLagi();
      if (find.text('Masuk').evaluate().isNotEmpty) {
        await uji.ketikPin('2580');
        await uji.ketuk('Masuk');
      }
      Future<void> jual() async {
        await uji.ketuk('Beras Pandan Wangi 5 kg');
        await uji.ketuk('Kopi Sachet');
        if (nama == 'hp') await uji.ketuk('Lanjut');
        await uji.ketuk('Bayar');
        await uji.ketuk('100.000');
        await uji.ketuk('Selesaikan');
      }

      await uji.ke('Pengaturan');
      await uji.ketuk('Printer');
      await potret('1-kosong');
      await uji.ketuk('Tambah printer');
      await potret('2-tambah');
      await uji.ketuk('Printer Struk 58');
      await potret('3-atur');
      await uji.ketuk('Cetak otomatis');
      await uji.ketuk('Simpan');
      await SimpananPrinter(uji.data).tambah(
        toko.tempat,
        toko.pemilik,
        sambungan: Sambungan.jaringan,
        alamat: '192.168.1.50',
        nama: 'Printer meja 2',
        lebarKertas: 80,
      );
      await uji.kabarHilang();
      await potret('4-daftar');
      await uji.ketuk('Isi struk');
      await uji.ketuk('Persen pajak');
      await tester.drag(
        find.byType(SingleChildScrollView).last,
        const Offset(0, 900),
      );
      await potret('5-isi-struk');
      await uji.kembali();
      await uji.ketuk('Buang perubahan');
      await uji.kembali();
      await uji.ke('Transaksi Kasir');
      await tester.tap(find.byTooltip('Tutup panduan'));
      await tester.pumpAndSettle();
      bluetooth.sebab = SebabGagalCetak.kertasHabis;
      await jual();
      await tester.ensureVisible(find.text('Cara memperbaiki'));
      await potret('6-gagal');
      await uji.ketuk('Cara memperbaiki');
      await potret('7-periksa');
      await uji.kembali();
      await uji.ketuk('Transaksi baru');
      await jual();
      await uji.ketuk('Transaksi baru');
      await potret('8-pita');
      await uji.ketuk('Lihat');
      await potret('9-belum-tercetak');
      bluetooth.sebab = null;
      await uji.ketuk('Cetak semua');
      await uji.kabarHilang();
      await uji.kembali();
      final nota = (await uji.data.select(uji.data.tabelNota).get()).last.id;
      unawaited(
        bukaRincianNota(tester.element(find.byType(Scaffold).last), nota),
      );
      await tester.pumpAndSettle();
      await potret('10-rincian');
      await uji.ketuk('Cetak struk');
      await potret('11-cetak-ulang');
      await uji.tutup();
    });

    testWidgets('cadangan $nama', (tester) async {
      aturLayar(tester, ukuran);
      final tempat = TempatUji()
        ..daftarOtomatis = [DateTime(2026, 12, 20, 9), DateTime(2026, 8, 2, 7)];
      var bebas = 212 * satuMb;
      final uji = await AplikasiUji.buka(
        tester,
        bingkai: bingkai,
        pembuka: true,
        ganti: [
          penyediaTempatCadangan.overrideWith((_) async => tempat),
          penyediaRuangNota.overrideWith((_) async => RuangUji()),
          penyediaBacaRuang.overrideWithValue(
            () async => (bebas: bebas, semua: 64 * 1024 * satuMb),
          ),
        ],
      );
      uji.ganti = [
        ...uji.ganti,
        penyediaJendelaBerkas.overrideWithValue(JendelaUji()),
      ];
      await uji.bukaLagi();
      Future<void> potret(String layar) =>
          simpan(tester, 'cadangan/$layar-$nama');
      await potret('01-pembuka');
      await uji.ketuk('Kembalikan dari cadangan');
      await potret('02-pilih-file');
      tempat.hasilPeriksa = (_) => const BukanCadangan();
      await uji.ketuk('Pilih file cadangan');
      await potret('03-salah');
      tempat.hasilPeriksa = (sandi) =>
          sandi == null ? const KataSandiCadangan(salah: false) : contohIsi;
      await uji.ketuk('Pilih file cadangan');
      await potret('04-terkunci');
      await uji.isi('Kata sandi', 'contoh saja');
      await uji.ketuk('Buka');
      await potret('05-isi');
      await uji.kembali();
      await uji.kembali();
      await uji.siap(halaman: 'Transaksi Kasir');
      final toko = await _isiToko(uji.data);
      await SimpananShift(uji.data).buka(
        toko.tempat,
        toko.pemilik,
        laciId: (await uji.data.select(uji.data.tabelLaci).getSingle()).id,
        uangAwal: 100000,
      );
      await toko.jualNota(toko.isiKeranjang([toko.baris(null, harga: 10000)]));
      await uji.bukaLagi();
      if (find.text('Masuk').evaluate().isNotEmpty) {
        await uji.ketikPin('2580');
        await uji.ketuk('Masuk');
      }
      await potret('06-pita-cadangan');
      await uji.ketuk('Simpan cadangan');
      await uji.ketikPin('2580');
      await uji.ketuk('Lanjut');
      await uji.ketuk('Kunci dengan kata sandi');
      await potret('07-simpan');
      await tester.tap(find.byTooltip('Tutup'));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Ingatkan nanti'));
      await uji.kabarHilang();
      await potret('08-pita-sedikit');
      await uji.ketuk('Kosongkan ruang');
      await potret('09-penyimpanan');
      await uji.kembali();
      bebas = 38 * satuMb;
      await uji.bukaLagi();
      await potret('10-pita-genting');
      await uji.ke('Pengaturan');
      await uji.ketuk('Cadangan');
      await potret('11-cadangan');
      await uji.tutup();
    });

    testWidgets('shift $nama', (tester) async {
      aturLayar(tester, ukuran);
      final uji = await LayarUji.buka(tester, bingkai: bingkai);
      final toko = uji.toko;
      Future<void> potret(String layar) => simpan(tester, 'shift/$layar-$nama');
      Future<void> jual(int harga, [JenisBayar cara = JenisBayar.tunai]) async {
        uji.aplikasi.maju(const Duration(minutes: 47));
        await uji.kerjakan(
          toko.jualNota(
            toko.isiKeranjang([toko.baris(null, harga: harga)]),
            bayar: [(cara, harga)],
          ),
        );
      }

      Future<void> kas(String jenis, String uang, String keterangan) async {
        uji.aplikasi.maju(const Duration(minutes: 12));
        await uji.ketuk(jenis, di: find.byType(Tombol));
        await uji.isi('Jumlah', uang);
        await uji.isi('Keterangan', keterangan);
        if (jenis == 'Kas keluar') await potret('4-kas-keluar');
        await uji.ketuk('Simpan', di: uji.dialog);
        await uji.kabarHilang();
      }

      await _isiToko(uji.data);
      await uji.menu('Transaksi Kasir');
      await potret('1-pengingat');
      await uji.menu('Shift Kasir');
      await uji.isi('Uang awal di laci', '200000');
      await potret('2-buka');
      await uji.ketuk('Buka shift');
      await uji.kabarHilang();
      await jual(87500);
      await jual(124000, JenisBayar.qris);
      await jual(46000);
      await kas('Kas masuk', '50000', 'Tambah uang receh');
      await kas('Kas keluar', '21000', 'Beli galon');
      await jual(132500);
      await tester.drag(find.byType(Scrollable).first, const Offset(0, 900));
      await potret('3-berjalan');
      await uji.ketuk('Tutup shift');
      await uji.isi('Uang yang ada di laci', '490000');
      await uji.isi('Ditinggal untuk shift berikutnya', '200000');
      await uji.isi('Catatan (boleh kosong)', 'Kembalian kurang teliti');
      await potret('5-tutup');
      await uji.ketuk('Hitung lembar');
      await potret('6-hitung-lembar');
      await uji.ketuk('Ketik jumlah');
      await uji.ketuk('Tutup shift');
      await potret('7-pastikan');
      await uji.ketuk('Ya, tutup shift');
      await uji.kabarHilang();
      await potret('8-rincian');
      await uji.kembali();
      await uji.ketuk('Riwayat Shift');
      await potret('9-riwayat');
      await uji.kembali();
      await uji.ketuk('Pengaturan Shift');
      await uji.ketuk('Sembunyikan hitungan dari kasir');
      await potret('10-pengaturan');
      await uji.kembali();
      await uji.menu('Pengaturan');
      await uji.sebagai('Sari Rahmawati');
      await uji.menu('Shift Kasir');
      await uji.ketuk('Buka shift');
      await uji.kabarHilang();
      await jual(64000);
      await potret('11-tersembunyi');
      await uji.tutup();
    });

    testWidgets('nota $nama', (tester) async {
      aturLayar(tester, ukuran);
      final uji = await LayarUji.buka(tester, bingkai: bingkai);
      final toko = uji.toko;
      Future<void> potret(String layar) => simpan(tester, 'nota/$layar-$nama');
      final beras = await uji.barang(
        'Beras Pandan Wangi 5 kg',
        hargaBeli: 62000,
        hargaJual: 72000,
        stok: 20000,
      );
      final kopi = await uji.barang(
        'Kopi Sachet',
        hargaBeli: 1500,
        hargaJual: 2000,
        stok: 90000,
      );
      final siti = await uji.kerjakan(toko.pelanggan('Bu Siti'));
      Future<void> jual(
        List<(String, String, int, int)> barang, {
        String? pelangganId,
        int? uangMuka,
      }) async {
        uji.aplikasi.maju(const Duration(minutes: 17));
        await uji.kerjakan(
          toko.jualNota(
            toko.isiKeranjang([
              for (final (id, nama, jumlah, harga) in barang)
                toko.baris(id, nama: nama, jumlah: jumlah, harga: harga),
            ], pelangganId: pelangganId),
            bayar: uangMuka == null ? null : [(JenisBayar.tunai, uangMuka)],
            kasbon: uangMuka != null,
          ),
        );
      }

      await jual(
        [
          (beras, 'Beras Pandan Wangi 5 kg', 2000, 72000),
          (kopi, 'Kopi Sachet', 10000, 2000),
        ],
        pelangganId: siti,
        uangMuka: 100000,
      );
      await jual([(kopi, 'Kopi Sachet', 5000, 2000)]);
      await jual([(beras, 'Beras Pandan Wangi 5 kg', 1000, 72000)]);

      await uji.menu('Daftar Nota');
      await uji.ketuk('Nota 1, Bu Siti');
      await potret('1-rincian');
      await uji.ketuk('Retur atau tukar barang');
      await tester.tap(find.byTooltip('Tambah Beras Pandan Wangi 5 kg'));
      await tester.pumpAndSettle();
      await uji.ketuk('Barang rusak');
      await tester.drag(
        find.byType(SingleChildScrollView).last,
        const Offset(0, 900),
      );
      await potret('2-retur');
      await tester.drag(
        find.byType(SingleChildScrollView).last,
        const Offset(0, -900),
      );
      await potret('3-retur-uang');
      await uji.ketuk('Simpan retur');
      await uji.kabarHilang();
      await potret('4-catatan-retur');
      await uji.kembali();
      await potret('5-sudah-diretur');
      await uji.kembali();
      await uji.ketuk('Nota 2');
      await uji.ketuk('Batalkan nota');
      await uji.ketuk('Salah input', di: uji.dialog);
      await potret('6-batal');
      await uji.ketuk('Batalkan nota', di: uji.dialog);
      await uji.kabarHilang();
      await uji.kembali();
      await uji.kembali();
      await potret('7-daftar');
      await uji.menu('Transaksi Kasir');
      await tester.tap(find.byTooltip('Tutup panduan'));
      await tester.pumpAndSettle();
      await uji.menu('Daftar Nota');
      await uji.ketuk('Nota 3');
      await uji.ketuk('Retur atau tukar barang');
      await uji.ketuk('Pilih semua');
      await uji.ketuk('Pelanggan batal');
      await uji.ketuk('Tukar barang');
      await uji.kabarHilang();
      await uji.ketuk('Kopi Sachet');
      await potret('8-tukar');
      if (nama == 'hp') {
        await uji.ketuk('Lanjut');
        await potret('9-tukar-keranjang');
      }
      await uji.tutup();
    });

    testWidgets('laporan $nama', (tester) async {
      aturLayar(tester, ukuran);
      final uji = await LayarUji.buka(tester, bingkai: bingkai);
      final toko = uji.toko;
      Future<void> potret(String layar) =>
          simpan(tester, 'laporan/$layar-$nama');
      final beras = await uji.barang(
        'Beras Pandan Wangi 5 kg',
        hargaBeli: 62000,
        hargaJual: 72000,
        stok: 200000,
      );
      final kopi = await uji.barang(
        'Kopi Sachet',
        hargaBeli: 1500,
        hargaJual: 2000,
        stok: 900000,
      );
      final siti = await uji.kerjakan(toko.pelanggan('Bu Siti'));
      final shift = SimpananShift(uji.data);
      final laci = (await uji.kerjakan(shift.pantauLaci(toko.tempat).first))
          .first
          .laci;
      // Tujuh hari, tiga nota sehari.
      for (final (hari, banyak) in [4, 7, 3, 0, 9, 6, 8].indexed) {
        if (hari > 0) uji.aplikasi.maju(const Duration(hours: 18));
        final buka = await uji.kerjakan(
          shift.buka(toko.tempat, toko.pemilik, laciId: laci.id, uangAwal: 0),
        );
        for (final (jam, jumlah) in [banyak, banyak * 2, banyak + 3].indexed) {
          uji.aplikasi.maju(const Duration(hours: 2));
          if (banyak == 0) continue;
          await uji.kerjakan(
            toko.jualNota(
              toko.isiKeranjang([
                toko.baris(
                  kopi,
                  nama: 'Kopi Sachet',
                  jumlah: jumlah * 1000,
                  harga: 2000,
                ),
                if (jam > 0)
                  toko.baris(
                    beras,
                    nama: 'Beras Pandan Wangi 5 kg',
                    jumlah: 1000,
                    harga: 72000,
                  ),
                if (jam == 2) toko.baris(null, nama: 'Es batu', harga: 3000),
              ], pelangganId: jam == 1 ? siti : null),
              bayar: jam == 1 ? [(JenisBayar.tunai, 20000)] : null,
              kasbon: jam == 1,
            ),
          );
        }
        if (hari < 6) {
          await uji.kerjakan(
            shift.tutup(
              toko.tempat,
              toko.pemilik,
              buka.id,
              terhitung: [110000, 150000, 121000, 0, 139000, 126000][hari],
            ),
          );
        }
      }

      Future<void> geser() async {
        await tester.drag(
          find.byType(SingleChildScrollView).first,
          const Offset(0, -620),
        );
        await tester.pumpAndSettle();
      }

      await uji.menu('Laporan');
      await potret('1-laporan');
      await uji.ketuk('Ringkasan Harian');
      await potret('2-harian');
      await geser();
      await potret('3-harian-bawah');
      await uji.kembali();
      await uji.ketuk('Laporan Penjualan');
      await potret('4-penjualan');
      await tester.ensureVisible(find.byType(GrafikBatang));
      await tester.pumpAndSettle();
      await potret('5-grafik');
      await uji.ketuk('Saring');
      await potret('6-saring');
      await tester.tap(find.byTooltip('Tutup'));
      await tester.pumpAndSettle();
      await uji.ketuk('Pilih tanggal');
      await potret('7-tanggal');
      await tester.tap(find.byTooltip('Tutup'));
      await tester.pumpAndSettle();
      await uji.kembali();
      await uji.ketuk('Laporan Transaksi');
      await uji.ketuk('Bulan ini');
      await potret('8-transaksi');
      await uji.kembali();
      await uji.ketuk('Laporan Shift');
      await potret('9-shift');
      await uji.kembali();
      await uji.tutup();
    });

    testWidgets('kasir $nama', (tester) async {
      aturLayar(tester, ukuran);
      final uji = await AplikasiUji.buka(tester, bingkai: bingkai);
      Future<void> potret(String layar) => simpan(tester, 'kasir/$layar-$nama');
      Future<void> tutupDialog() async {
        await tester.tap(find.byTooltip('Tutup'));
        await tester.pumpAndSettle();
      }

      await uji.siap(halaman: 'Transaksi Kasir');
      await potret('1-kosong');
      await uji.ketuk('Ketik harga saja');
      await potret('2-ketik-harga');
      await tutupDialog();

      final toko = await _isiToko(uji.data);
      await tester.pumpAndSettle();
      // Panduannya mendorong daftar barang ke luar layar.
      await tester.tap(find.byTooltip('Tutup panduan'));
      await tester.pumpAndSettle();
      for (var i = 0; i < 2; i++) {
        await tester.tap(find.text('Teh Botol 350 ml').first);
        await tester.pumpAndSettle();
      }
      await uji.ketuk('Beras Pandan Wangi 5 kg');
      await uji.ketuk('Telur Ayam');
      await uji.ketuk('Uang pembeli');
      await uji.isi('Dibeli seharga', '20000');
      await tester.pump();
      await potret('3-timbangan');
      await uji.ketuk('Tambahkan', di: uji.dialog);
      await potret('4-daftar');
      if (nama == 'hp') await uji.ketuk('Lanjut');
      await uji.ketuk('Diskon');
      await potret('5-diskon');
      await uji.ketuk('Langganan', di: uji.dialog);
      await uji.ketuk('Pelanggan');
      await potret('6-pelanggan');
      await uji.ketuk('Bu Rina', di: uji.dialog);
      await potret('7-keranjang');
      await uji.ketuk('Beras Pandan Wangi 5 kg', di: find.byType(Kartu));
      await potret('8-ubah-barang');
      await tutupDialog();
      if (nama == 'hp') await uji.kembali();
      await SimpananPengaturan(uji.data).simpan(
        toko.tempat,
        toko.pemilik,
        SetelanKasir.tampilan,
        TampilanBarang.kotak,
      );
      await potret('9-kotak');

      await uji.ke('Pengaturan');
      await uji.ketuk('Transaksi');
      await potret('10-pengaturan-transaksi');
      for (final (layar, halaman) in [
        (
          '11-potongan',
          LayarPotongan(tempat: toko.tempat, pelaku: toko.pemilik),
        ),
        (
          '12-pelanggan',
          LayarPelanggan(tempat: toko.tempat, pelaku: toko.pemilik),
        ),
      ]) {
        tester
            .state<NavigatorState>(find.byType(Navigator).first)
            .push(MaterialPageRoute<void>(builder: (_) => halaman));
        await potret(layar);
      }
      final kamera = KameraUji();
      MobileScannerPlatform.instance = kamera;
      tester
          .state<NavigatorState>(find.byType(Navigator).first)
          .push(
            MaterialPageRoute<void>(
              builder: (_) => LayarKamera(
                terbaca: (_) async => 'Teh Botol 350 ml: 2 Botol di keranjang',
              ),
            ),
          );
      await tester.pumpAndSettle();
      kamera.lihat([barcode('8990001')]);
      await tester.pumpAndSettle();
      await potret('13-scan-kamera');
      await uji.tutup();
    });
  }
}

/// Barang, potongan, dan pelanggan karangan.
Future<TokoUji> _isiToko(DataKasirio d) async {
  final toko = await TokoUji.dariData(d);
  final waktu = d.sekarang();
  final kategori = <String, String>{};
  for (final nama in ['Sembako', 'Minuman', 'Kebersihan']) {
    final id = kategori[nama] = idBaru();
    await d
        .into(d.tabelKategori)
        .insert(
          TabelKategoriCompanion.insert(
            id: id,
            usahaId: toko.tempat.usahaId,
            nama: nama,
            dibuatPada: waktu,
            diubahPada: waktu,
          ),
        );
  }
  for (final (nama, jenis, satuan, jual, beli, stok, diskon) in [
    ('Beras Pandan Wangi 5 kg', 'Sembako', 'Karung', 78500, 71000, 12000, null),
    ('Telur Ayam', 'Sembako', 'kg', 28000, 25500, 8500, null),
    ('Gula Pasir', 'Sembako', 'kg', 17500, 15800, 24000, null),
    ('Teh Botol 350 ml', 'Minuman', 'Botol', 5000, 3600, 1000, null),
    ('Kopi Sachet', 'Minuman', 'Pcs', 2000, 1500, 60000, null),
    ('Air Mineral 600 ml', 'Minuman', 'Botol', 4000, 2300, 0, null),
    ('Sabun Mandi', 'Kebersihan', 'Pcs', 4500, 3400, 30000, 1000),
    ('Sampo Botol', 'Kebersihan', 'Botol', 24500, 20000, 7000, null),
  ]) {
    final id = await toko.barang(
      nama,
      kategoriId: kategori[jenis],
      hargaJual: jual,
    );
    await (d.update(d.tabelBarang)..where((t) => t.id.equals(id))).write(
      TabelBarangCompanion(
        satuan: Value(satuan),
        hargaBeli: Value(beli),
        diskonPersen: Value(diskon),
      ),
    );
    if (stok > 0) await toko.stok(id, stok);
  }
  final potongan = SimpananPotongan(d);
  await potongan.simpanDiskon(
    toko.tempat,
    toko.pemilik,
    nama: 'Langganan',
    persen: 500,
  );
  await potongan.simpanPajak(
    toko.tempat,
    toko.pemilik,
    nama: 'PPN',
    persen: 1100,
    bawaan: true,
  );
  await potongan.simpanBiaya(
    toko.tempat,
    toko.pemilik,
    nama: 'Bungkus',
    rupiah: 1000,
    otomatis: false,
  );
  for (final (nama, telepon) in [
    ('Bu Rina', '0812-0000-0001'),
    ('Pak Budi', null),
  ]) {
    await d
        .into(d.tabelPelanggan)
        .insert(
          TabelPelangganCompanion.insert(
            id: idBaru(),
            usahaId: toko.tempat.usahaId,
            nama: nama,
            telepon: Value(telepon),
            dibuatPada: waktu,
            diubahPada: waktu,
          ),
        );
  }
  await SimpananPengaturan(d)
      .simpan(toko.tempat, toko.pemilik, SetelanKasir.jualNominal, true);
  return toko;
}
