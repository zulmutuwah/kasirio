import 'dart:async';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:kasir/data/data_kasirio.dart';
import 'package:kasir/data/simpanan/simpanan_printer.dart';
import 'package:kasir/data/simpanan/simpanan_struk.dart';
import 'package:kasir/data/tabel/printer.dart';
import 'package:kasir/fitur/kasir/bayar/layar_selesai.dart';
import 'package:kasir/fitur/struk/cetak.dart';
import 'package:kasir/fitur/struk/layar_rincian_nota.dart';
import 'package:kasir/perangkat/printer.dart';
import 'package:kasir/tampilan/tampilan.dart';
import 'package:material_ui/material_ui.dart';

import '../alat.dart';
import '../data/alat_data.dart';
import '../data/alat_nota.dart';
import '../fitur/barang/alat_layar_barang.dart';
import 'alat_struk.dart';

class _Uji {
  _Uji(this.layar, this.jaringan, this.bluetooth, this.dibagikan);

  final LayarUji layar;
  final PrinterUji jaringan;
  final PrinterCariUji bluetooth;
  final List<(Uint8List, String)> dibagikan;

  WidgetTester get tester => layar.tester;
  TokoUji get toko => layar.toko;
  SimpananPrinter get simpanan => SimpananPrinter(layar.data);

  Future<Printer> printer({
    String nama = 'Printer kasir',
    String alamat = '192.168.1.50',
    bool otomatis = false,
  }) => layar.kerjakan(() async {
    final p = await simpanan.tambah(
      toko.tempat,
      toko.pemilik,
      sambungan: Sambungan.jaringan,
      alamat: alamat,
      nama: nama,
    );
    if (!otomatis) return p;
    final baru = p.copyWith(cetakOtomatis: true);
    await simpanan.ubah(toko.tempat, toko.pemilik, baru);
    return baru;
  }());

  /// Satu nota Rp 14.000, dari kasir sampai layar selesai.
  Future<void> jual() async {
    if (find.text('Lanjut').evaluate().isEmpty) await layar.ketuk('Teh');
    if (find.text('Lanjut').evaluate().isNotEmpty) await layar.ketuk('Lanjut');
    await layar.ketuk('Bayar');
    await tester.tap(find.widgetWithText(Tombol, 'Selesaikan'));
    for (var i = 0; i < 40; i++) {
      await tester.pump(const Duration(milliseconds: 20));
    }
    expect(find.byType(LayarSelesai), findsOneWidget);
  }

  Future<String> notaTerakhir() async =>
      (await layar.data.select(layar.data.tabelNota).get()).last.id;

  Future<int> belum() async => (await SimpananStruk(
    layar.data,
  ).pantauBelum(toko.tempat, toko.pemilik.stafId).first).length;

  void bukaNota(String id) => unawaited(
    bukaRincianNota(tester.element(find.byType(Scaffold).last), id),
  );
}

void main() {
  setUpAll(muatHuruf);

  Future<_Uji> siap(
    WidgetTester tester, {
    Size ukuran = const Size(360, 780),
    double skala = 1,
  }) async {
    aturLayar(tester, ukuran, skala: skala);
    final layar = await LayarUji.buka(tester);
    final uji = _Uji(layar, PrinterUji(), PrinterCariUji(), []);
    layar.aplikasi.ganti = [
      penyediaJalurPrinter.overrideWithValue({
        Sambungan.bluetooth: uji.bluetooth,
        Sambungan.jaringan: uji.jaringan,
      }),
      penyediaBagikanGambar.overrideWithValue(
        (png, {required nama}) async => uji.dibagikan.add((png, nama)),
      ),
    ];
    final id = await layar.barang('Teh', hargaJual: 14000, stok: 90000);
    expect(id, isNotEmpty);
    await layar.aplikasi.bukaLagi();
    if (find.text('Masuk').evaluate().isNotEmpty) {
      await layar.ketikPin('2580');
      await layar.ketuk('Masuk');
    }
    return uji;
  }

  Future<void> kePrinter(_Uji uji) async {
    await uji.layar.menu('Pengaturan');
    await uji.layar.ketuk('Printer');
  }

  for (final (nama, ukuran) in ukuranLayar) {
    for (final skala in [1.0, 1.5]) {
      testWidgets('muat dan mudah disentuh di $nama, huruf ${skala}x', (
        tester,
      ) async {
        final semantik = tester.ensureSemantics();
        final uji = await siap(tester, ukuran: ukuran, skala: skala);
        await uji.printer(nama: 'Printer kasir depan yang namanya panjang');
        await uji.printer(nama: 'Printer dapur', alamat: '192.168.1.51');
        uji.jaringan.sebab = SebabGagalCetak.tidakTersambung;

        await uji.jual();
        await uji.layar.ketuk('Cetak struk');
        await periksaSentuh(tester);
        await uji.layar.ketuk('Printer lain');
        await periksaSentuh(tester);
        await tester.tap(find.byTooltip('Tutup'));
        await tester.pumpAndSettle();
        await uji.layar.ketuk('Cara memperbaiki');
        await periksaSentuh(tester);
        await uji.layar.kembali();
        await uji.layar.ketuk('Transaksi baru');
        await periksaSentuh(tester);

        await kePrinter(uji);
        await periksaSentuh(tester);
        await uji.layar.ketuk('Struk Belum Tercetak');
        await periksaSentuh(tester);
        await uji.layar.ketuk('Nota 1, Rp\u00a014.000');
        await periksaSentuh(tester);
        await uji.layar.ketuk('Cetak struk');
        await periksaSentuh(tester);
        await tester.tap(find.byTooltip('Tutup'));
        await tester.pumpAndSettle();
        await uji.layar.kembali();
        await uji.layar.kembali();

        await uji.layar.ketuk('Isi struk');
        await periksaSentuh(tester);
        await uji.layar.kembali();
        await uji.layar.ketuk('Printer dapur');
        await periksaSentuh(tester);
        await uji.layar.kembali();
        await uji.layar.ketuk('Tambah printer');
        await periksaSentuh(tester);
        await uji.layar.ketuk('Jaringan');
        await periksaSentuh(tester);
        await uji.layar.tutup();
        semantik.dispose();
      });
    }
  }

  testWidgets('printer lambat tidak menahan nota berikutnya', (tester) async {
    final uji = await siap(tester);
    await uji.printer(otomatis: true);
    uji.jaringan.tahan = Completer();

    await uji.jual();
    expect(find.text('Mencetak struk'), findsOneWidget);
    await uji.layar.ketuk('Transaksi baru');
    await uji.jual();
    expect(find.text('Mencetak struk'), findsOneWidget);
    expect(uji.jaringan.kiriman, isEmpty);

    uji.jaringan.tahan!.complete();
    await tester.pumpAndSettle();
    expect(find.text('Struk dikirim ke Printer kasir'), findsOneWidget);
    // Bergiliran, masing-masing sekali, dan bukan cetak ulang.
    expect(uji.jaringan.kiriman, hasLength(2));
    expect(uji.jaringan.terakhir, isNot(contains('CETAK ULANG')));
    await uji.layar.tutup();
  });

  testWidgets('tidak mencetak sendiri kalau tidak diminta', (tester) async {
    final uji = await siap(tester);
    await uji.printer();
    await uji.jual();
    expect(uji.jaringan.kiriman, isEmpty);
    await uji.layar.ketuk('Cetak struk');
    expect(uji.jaringan.kiriman, hasLength(1));
    // Tombol Cetak lagi selalu ada, karena tidak semua printer melapor.
    await uji.layar.ketuk('Cetak lagi');
    expect(uji.jaringan.terakhir, contains('CETAK ULANG'));
    await uji.layar.tutup();
  });

  testWidgets('gagal, lanjut jualan, lalu dicetak dari daftar', (tester) async {
    final uji = await siap(tester);
    await uji.printer(otomatis: true);
    uji.jaringan.sebab = SebabGagalCetak.kertasHabis;

    await uji.jual();
    expect(find.textContaining('notanya sudah tersimpan'), findsOneWidget);
    expect(
      find.textContaining('Kertas di Printer kasir habis'),
      findsOneWidget,
    );
    expect(find.text('Printer lain'), findsNothing);
    await uji.layar.ketuk('Transaksi baru');
    expect(find.text('1 struk belum tercetak'), findsOneWidget);
    await uji.jual();
    await uji.layar.ketuk('Transaksi baru');
    expect(find.text('2 struk belum tercetak'), findsOneWidget);

    // Printer tersambung lagi: tidak ada yang tercetak sendiri.
    uji.jaringan.sebab = null;
    await tester.pump(const Duration(minutes: 5));
    expect(uji.jaringan.kiriman, isEmpty);

    // Tetap ada setelah aplikasi dibuka lagi.
    await uji.layar.aplikasi.bukaLagi();
    if (find.text('Masuk').evaluate().isNotEmpty) {
      await uji.layar.ketikPin('2580');
      await uji.layar.ketuk('Masuk');
    }
    await uji.layar.ketuk('Lihat');
    await uji.layar.ketuk('Cetak semua');
    // Satu demi satu, jadi butuh beberapa putaran.
    for (var i = 0; i < 40; i++) {
      await tester.pump(const Duration(milliseconds: 20));
    }
    await tester.pumpAndSettle();
    expect(uji.jaringan.kiriman, hasLength(2));
    expect(uji.jaringan.terakhir, isNot(contains('CETAK ULANG')));
    expect(find.text('Tidak ada struk yang tertunda'), findsOneWidget);
    await uji.layar.kembali();
    expect(find.textContaining('belum tercetak'), findsNothing);
    await uji.layar.tutup();
  });

  testWidgets('pita bisa ditutup, dan muncul lagi untuk struk lain', (
    tester,
  ) async {
    final uji = await siap(tester);
    await uji.printer(otomatis: true);
    uji.jaringan.sebab = SebabGagalCetak.tidakTersambung;
    await uji.jual();
    await uji.layar.ketuk('Transaksi baru');
    await tester.tap(find.byTooltip('Tutup pengingat struk'));
    await tester.pumpAndSettle();
    expect(find.text('1 struk belum tercetak'), findsNothing);
    await uji.jual();
    await uji.layar.ketuk('Transaksi baru');
    expect(find.text('2 struk belum tercetak'), findsOneWidget);
    await uji.layar.tutup();
  });

  testWidgets('daftar dikosongkan lalu diurungkan', (tester) async {
    final uji = await siap(tester);
    await uji.printer(otomatis: true);
    uji.jaringan.sebab = SebabGagalCetak.tidakTersambung;
    await uji.jual();
    await uji.layar.ketuk('Transaksi baru');
    await uji.layar.ketuk('Lihat');
    await uji.layar.ketuk('Cetak');
    expect(find.textContaining('tidak tersambung'), findsOneWidget);
    await uji.layar.ketuk('Kosongkan daftar');
    expect(find.text('Tidak ada struk yang tertunda'), findsOneWidget);
    await uji.layar.ketuk('Urungkan');
    expect(find.text('Nota 1, Rp\u00a014.000'), findsOneWidget);
    await uji.layar.tutup();
  });

  testWidgets('printer lain hanya untuk satu struk', (tester) async {
    final uji = await siap(tester);
    final utama = await uji.printer(otomatis: true);
    await uji.printer(nama: 'Printer dapur', alamat: '192.168.1.51');
    uji.jaringan.sebab = SebabGagalCetak.tidakTersambung;
    await uji.jual();
    uji.jaringan.sebab = null;
    await uji.layar.ketuk('Printer lain');
    await uji.layar.ketuk('Printer dapur', di: uji.layar.dialog);
    expect(uji.jaringan.kiriman.single.$1, '192.168.1.51');
    expect(uji.jaringan.terakhir, isNot(contains('CETAK ULANG')));
    expect(find.text('Struk dikirim ke Printer dapur'), findsOneWidget);
    final semua = await uji.layar.kerjakan(uji.simpanan.semua(uji.toko.tempat));
    expect(semua.first.id, utama.id);
    expect(await uji.layar.kerjakan(uji.belum()), 0);
    await uji.layar.tutup();
  });

  testWidgets('tanpa printer: ditawari mengatur, dan struk bisa dibagikan', (
    tester,
  ) async {
    final uji = await siap(tester);
    await uji.jual();
    await uji.layar.ketuk('Cetak struk');
    expect(find.text('Belum ada printer'), findsOneWidget);
    await uji.layar.ketuk('Atur printer');
    expect(find.text('Tambah printer'), findsOneWidget);
    await uji.layar.kembali();
    await tester.tap(find.text('Bagikan struk'));
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 500)),
    );
    await tester.pumpAndSettle();
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 500)),
    );
    await tester.pumpAndSettle();
    final (png, nama) = uji.dibagikan.single;
    expect(png.take(4), [0x89, 0x50, 0x4e, 0x47]);
    expect(nama, startsWith('Struk '));
    // Membagikan tidak dihitung sebagai cetak.
    expect(await uji.toko.banyak('cetak_struk'), 0);
    await uji.layar.tutup();
  });

  testWidgets('Langkah pertama membuka printer dan menandainya selesai', (
    tester,
  ) async {
    final uji = await siap(tester);
    await uji.layar.ketuk('Hubungkan printer struk');
    await uji.layar.ketuk('Tambah printer');
    uji.bluetooth.ditemukan = [];
    await uji.layar.ketuk('Jaringan');
    await uji.layar.isi('Alamat IP printer', '192.168.1');
    await uji.layar.ketuk('Sambungkan');
    expect(find.textContaining('Tulis seperti'), findsOneWidget);
    await uji.layar.isi('Alamat IP printer', '192,168,1,50');
    await uji.layar.ketuk('Sambungkan');
    expect(find.textContaining('Printer ditambahkan'), findsOneWidget);
    await uji.layar.ketuk('Simpan');
    await uji.layar.kembali();
    expect(find.text('Hubungkan printer struk'), findsOneWidget);
    expect(find.text('Sudah'), findsNWidgets(2));
    await uji.layar.tutup();
  });

  testWidgets('printer jaringan yang mati tetap bisa disimpan', (tester) async {
    final uji = await siap(tester);
    await kePrinter(uji);
    await uji.layar.ketuk('Tambah printer');
    await uji.layar.ketuk('Jaringan');
    uji.jaringan.sebab = SebabGagalCetak.tidakTersambung;
    await uji.layar.isi('Alamat IP printer', '192.168.1.50');
    await uji.layar.ketuk('Sambungkan');
    expect(find.textContaining('belum menjawab'), findsOneWidget);
    await uji.layar.ketuk('Simpan saja');
    expect(find.text('Atur Printer'), findsOneWidget);
    await uji.layar.tutup();
  });

  testWidgets('Bluetooth: izin, mati, belum dipasangkan, lalu dipilih', (
    tester,
  ) async {
    final uji = await siap(tester);
    await kePrinter(uji);
    uji.bluetooth.halangan = SebabGagalCetak.izinDitolak;
    await uji.layar.ketuk('Tambah printer');
    expect(find.textContaining('perlu izin'), findsOneWidget);
    await uji.layar.ketuk('Buka pengaturan aplikasi');
    uji.bluetooth.halangan = SebabGagalCetak.bluetoothMati;
    await uji.layar.ketuk('Izinkan');
    expect(find.textContaining('Bluetooth perangkat ini mati'), findsOneWidget);
    await uji.layar.ketuk('Buka pengaturan Bluetooth');
    expect(uji.bluetooth.dibuka, ['izin', 'bluetooth']);
    uji.bluetooth.halangan = null;
    await uji.layar.ketuk('Cari lagi');
    expect(find.text('Belum ada yang dipasangkan'), findsOneWidget);
    uji.bluetooth.ditemukan = [(nama: 'RPP02', alamat: '00:11:22:33:44:55')];
    await uji.layar.ketuk('Cari lagi');
    await uji.layar.ketuk('RPP02');
    expect(find.text('Atur Printer'), findsOneWidget);
    await uji.layar.ketuk('Cetak percobaan');
    expect(uji.bluetooth.kiriman.single.$1, '00:11:22:33:44:55');
    expect(uji.bluetooth.terakhir, contains('CETAK PERCOBAAN'));
    await uji.layar.ketuk('Simpan');
    await uji.layar.ketuk('Tambah printer');
    expect(find.text('Sudah ditambahkan'), findsOneWidget);
    await uji.layar.tutup();
  });

  testWidgets('atur printer: kertas, cetak otomatis, hapus dan urungkan', (
    tester,
  ) async {
    final uji = await siap(tester);
    await uji.printer();
    await uji.printer(nama: 'Printer dapur', alamat: '192.168.1.51');
    await kePrinter(uji);
    await uji.layar.ketuk('Printer dapur');
    expect(find.text('Cetak otomatis'), findsNothing);
    await uji.layar.ketuk('80 mm');
    expect(find.text('48'), findsOneWidget);
    await uji.layar.ketuk('Jadikan printer utama');
    await uji.layar.ketuk('Cetak otomatis');
    await uji.layar.kembali();
    expect(find.text('Perubahan belum disimpan'), findsOneWidget);
    await uji.layar.ketuk('Lanjut mengisi');
    await uji.layar.ketuk('Simpan');
    final p = (await uji.layar.kerjakan(uji.simpanan.semua(uji.toko.tempat)))
        .first;
    expect(p.nama, 'Printer dapur');
    expect((p.lebarKertas, p.hurufPerBaris, p.cetakOtomatis), (80, 48, true));

    await uji.layar.kabarHilang();
    await uji.layar.ketuk('Printer dapur');
    await uji.layar.ketuk('Hapus printer');
    expect(find.text('Printer dapur'), findsNothing);
    await uji.layar.ketuk('Urungkan');
    expect(find.text('Printer dapur'), findsOneWidget);
    await uji.layar.tutup();
  });

  testWidgets('isi struk: contohnya langsung berubah, lalu tersimpan', (
    tester,
  ) async {
    final uji = await siap(tester);
    await uji.printer();
    await kePrinter(uji);
    await uji.layar.ketuk('Isi struk');
    bool ada(String teks) =>
        find.textContaining(teks, findRichText: true).evaluate().isNotEmpty;
    expect(ada('Pajak 10%'), isFalse);
    await uji.layar.ketuk('Persen pajak');
    expect(ada('Pajak 10%'), isTrue);
    await uji.layar.isi('Tulisan di atas (boleh kosong)', 'Buka 24 jam');
    await uji.layar.ketuk('Cetak percobaan');
    expect(uji.jaringan.terakhir, contains('Buka 24 jam'));
    await uji.layar.ketuk('Simpan');
    final isi = await uji.layar.kerjakan(
      SimpananStruk(uji.layar.data).setelan(uji.toko.tempat),
    );
    expect((isi.atas, isi.persenPajak), ('Buka 24 jam', true));
    await uji.layar.tutup();
  });

  testWidgets('rincian nota dan cetak ulang tiga lembar', (tester) async {
    final uji = await siap(tester);
    await uji.printer();
    await uji.jual();
    await uji.layar.ketuk('Transaksi baru');
    uji.bukaNota(await uji.layar.kerjakan(uji.notaTerakhir()));
    await tester.pumpAndSettle();
    expect(find.text('Belum pernah tercetak'), findsOneWidget);
    uji.layar.tidakAdaModal();
    await uji.layar.ketuk('Cetak struk');
    await uji.layar.ketuk('Cetak di Printer kasir');
    expect(find.textContaining('Tercetak 1 kali'), findsOneWidget);
    expect(uji.jaringan.terakhir, isNot(contains('CETAK ULANG')));

    await uji.layar.ketuk('Cetak struk');
    expect(find.text('Cetak ulang struk'), findsOneWidget);
    await uji.layar.ketuk('3', di: uji.layar.dialog);
    await uji.layar.ketuk('Cetak di Printer kasir');
    expect('CETAK ULANG'.allMatches(uji.jaringan.terakhir), hasLength(3));

    // Cetak ulang yang gagal tidak masuk daftar.
    uji.jaringan.sebab = SebabGagalCetak.tidakTersambung;
    await uji.layar.ketuk('Cetak struk');
    await uji.layar.ketuk('Cetak di Printer kasir');
    expect(find.textContaining('Cetak ulang gagal.'), findsOneWidget);
    expect(await uji.layar.kerjakan(uji.belum()), 0);
    await uji.layar.tutup();
  });

  testWidgets('kasir melihat dan memeriksa printer, tetapi tidak mengatur', (
    tester,
  ) async {
    final uji = await siap(tester);
    await uji.printer();
    await uji.layar.menu('Pengaturan');
    await uji.layar.sebagai('Sari');
    await kePrinter(uji);
    expect(find.text('Tambah printer'), findsNothing);
    expect(find.text('Isi struk'), findsNothing);
    await uji.layar.ketuk('Printer kasir');
    expect(find.text('Printer siap dipakai.'), findsOneWidget);
    await uji.layar.tutup();
  });

  testWidgets('admin stok tidak melihat printer', (tester) async {
    final uji = await siap(tester);
    await uji.printer();
    await uji.layar.menu('Pengaturan');
    await uji.layar.sebagai('Dimas', tugas: 'Admin stok');
    await uji.layar.menu('Pengaturan');
    expect(find.text('Printer'), findsNothing);
    await uji.layar.tutup();
  });
}
