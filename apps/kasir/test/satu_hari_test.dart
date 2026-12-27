import 'dart:io';

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:inti_dart/inti_dart.dart' hide Diskon;
import 'package:kasir/aplikasi/gerbang.dart';
import 'package:kasir/aplikasi/penyedia.dart';
import 'package:kasir/aplikasi/penyedia_cadangan.dart';
import 'package:kasir/data/data_kasirio.dart';
import 'package:kasir/data/tabel/nota.dart';
import 'package:kasir/data/tabel/pembayaran.dart';
import 'package:kasir/data/tabel/printer.dart';
import 'package:kasir/fitur/kasir/bagian/daftar_barang.dart';
import 'package:kasir/fitur/kasir/bayar/layar_selesai.dart';
import 'package:kasir/main.dart';
import 'package:kasir/perangkat/berkas.dart';
import 'package:kasir/perangkat/printer.dart';
import 'package:kasir/tampilan/tampilan.dart';
import 'package:material_ui/material_ui.dart';

import 'alat.dart';
import 'alat_aplikasi.dart';
import 'data/alat_cocok.dart';
import 'data/alat_data.dart';
import 'data/cadangan/alat_cadangan.dart';
import 'fitur/cadangan/alat_layar_cadangan.dart';
import 'struk/alat_struk.dart';

/// Satu hari di toko, dari HP baru sampai pindah HP. Semuanya lewat layar.
/// Yang karangan hanya printer, jendela pilih file, dan hash PIN.
class _Hari {
  _Hari(this.uji, this.printer);

  final AplikasiUji uji;
  final PrinterUji printer;

  WidgetTester get tester => uji.tester;
  DataKasirio get data => uji.data;

  Future<void> tanda(String nama) async {
    await tester.ensureVisible(find.byTooltip(nama));
    await tester.tap(find.byTooltip(nama));
    await tester.pumpAndSettle();
  }

  Future<void> isi(String label, String teks) async {
    await uji.isi(label, teks);
    await tester.pumpAndSettle();
  }

  Future<void> pin(String pin) async {
    for (final angka in pin.split('')) {
      await uji.ketuk(angka, di: find.byType(TombolPin));
    }
  }

  Future<void> manajemen(String judul) async {
    await uji.ke('Manajemen');
    await uji.ketuk(judul);
  }

  Future<void> barang(String nama, int beli, int jual, int stok) async {
    await uji.ketuk('Tambah barang');
    await isi('Nama barang', nama);
    await isi('Stok yang ada sekarang', '$stok');
    await isi('Harga beli per Pcs', '$beli');
    await isi('Harga jual per Pcs', '$jual');
    await uji.ketuk('Simpan');
    await uji.kabarHilang();
  }

  /// Memilih barang di kasir, sampai keranjangnya terbuka.
  Future<void> pilih(List<String> barang) async {
    for (final b in barang) {
      await uji.ketuk(b, di: find.byType(DaftarBarangKasir));
    }
    await uji.ketuk('Lanjut');
  }

  Future<void> selesaikan() async {
    await uji.ketuk('Selesaikan');
    expect(find.byType(LayarSelesai), findsOneWidget);
  }

  Future<void> jual(List<String> barang, {String? cara}) async {
    await pilih(barang);
    await uji.ketuk('Bayar');
    if (cara != null) await uji.ketuk(cara);
    await selesaikan();
    await uji.ketuk('Transaksi baru');
  }

  Future<void> tahan(String nama) async {
    await uji.ketuk('Tahan');
    await isi('Nama pesanan (boleh kosong)', nama);
    await uji.ketuk('Tahan', di: uji.dialog);
    await uji.kabarHilang();
  }

  Future<void> bukaPesanan() async {
    await tester.tap(find.byIcon(Icons.receipt_long_outlined));
    await tester.pumpAndSettle();
  }

  Future<void> bukaNota(String judul) async {
    await uji.ke('Daftar Nota');
    await tester.scrollUntilVisible(
      find.text(judul),
      200,
      scrollable: find
          .byWidgetPredicate(
            (w) => w is Scrollable && w.axisDirection == AxisDirection.down,
          )
          .last,
    );
    await tester.pumpAndSettle();
    await uji.ketuk(judul);
  }

  Future<void> kembaliKeKasir() async {
    while (find.byType(DrawerButton).evaluate().isEmpty) {
      await uji.kembali();
    }
    await uji.ke('Transaksi Kasir');
  }

  Future<void> gantiKe(String nama, String kode) async {
    await uji.ke('Pengaturan');
    await uji.gantiKasir();
    await uji.ketuk(nama);
    await pin(kode);
    await uji.ketuk('Masuk');
    await uji.kabarHilang();
  }

  void nilai(String nama, String isi) => expect(
    find.bySemanticsLabel(
      RegExp('${RegExp.escape(nama)}\\s+${RegExp.escape(isi)}'),
    ),
    findsWidgets,
    reason: '$nama $isi',
  );
}

Future<int> _angka(DataKasirio data, String sql) async =>
    (await data.customSelect('SELECT ($sql) AS j').getSingle()).read<int>('j');

/// Jumlah bayar per jenis, dari semua nota.
Future<Map<String, int>> _perJenis(DataKasirio data) async => {
  for (final b
      in await data
          .customSelect(
            'SELECT jenis, sum(jumlah) AS j FROM nota_bayar '
            'GROUP BY jenis HAVING j <> 0',
          )
          .get())
    b.read<String>('jenis'): b.read<int>('j'),
};

Future<Map<String, int>> _stok(DataKasirio data) async => {
  for (final b
      in await data
          .customSelect(
            'SELECT b.nama, s.jumlah FROM stok s '
            'INNER JOIN barang b ON b.id = s.barang_id',
          )
          .get())
    b.read<String>('nama'): b.read<int>('jumlah'),
};

void main() {
  setUpAll(muatHuruf);

  testWidgets('satu hari tanpa internet, lalu pindah HP', (tester) async {
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
    addTearDown(
      () => driftRuntimeOptions.dontWarnAboutMultipleDatabases = false,
    );
    // Tidak ada satu pun sambungan jaringan yang boleh dibuka.
    HttpOverrides.global = _TanpaInternet();
    addTearDown(() => HttpOverrides.global = null);
    final semantik = tester.ensureSemantics();
    aturLayar(tester, const Size(360, 780));
    String rp(int n) => tulisRupiah(n);

    final hpLama = (await tester.runAsync(folderUji))!;
    final hpBaru = (await tester.runAsync(folderUji))!;
    final printer = PrinterUji();
    final jendela = _JendelaSalin(File('${hpBaru.folder}/kiriman.kasirio'));
    final uji = await AplikasiUji.buka(
      tester,
      pembuka: true,
      penyimpanan: NativeDatabase(
        hpLama.database,
        setup: (db) => db
          ..execute('PRAGMA journal_mode = WAL')
          ..execute('PRAGMA synchronous = FULL'),
      ),
      ganti: [
        penyediaTempatCadangan.overrideWith((_) async => hpLama),
        penyediaRuangNota.overrideWith((_) async => RuangUji()),
        penyediaJendelaBerkas.overrideWithValue(jendela),
        penyediaBacaRuang.overrideWithValue(() async => null),
        penyediaJalurPrinter.overrideWithValue({
          Sambungan.jaringan: printer,
          Sambungan.bluetooth: PrinterCariUji(),
        }),
      ],
    );
    final hari = _Hari(uji, printer);
    final data = uji.data;

    // Toko baru, PIN, barang, pajak, printer, dan staf.
    await uji.siap();
    await uji.ketuk('Printer');
    await uji.ketuk('Tambah printer');
    await uji.ketuk('Jaringan');
    await hari.isi('Alamat IP printer', '192.168.1.50');
    await uji.ketuk('Sambungkan');
    await uji.ketuk('Simpan');
    await uji.kabarHilang();
    await uji.kembali();
    await uji.ketuk('Staf');
    await uji.tambahStaf('Sari', pin: '7391');
    await uji.kabarHilang();
    await uji.kembali();
    await hari.manajemen('Diskon, Pajak, Biaya');
    await uji.ketuk('Tambah pajak');
    await hari.isi('Nama', 'PPN');
    await hari.isi('Besar pajak (%)', '11');
    await uji.ketuk('Simpan', di: uji.dialog);
    await uji.kabarHilang();
    await uji.kembali();
    await uji.ketuk('Barang dan Jasa');
    await hari.barang('Teh', 3000, 5000, 20);
    await hari.barang('Beras', 12000, 15000, 10);
    await uji.kembali();

    // Pagi: buka shift.
    await uji.ke('Shift Kasir');
    await hari.isi('Uang awal di laci', '100000');
    await uji.ketuk('Buka shift');
    await uji.kabarHilang();
    await uji.ke('Transaksi Kasir');

    // Nota 1: tunai dengan kembalian, struknya gagal.
    await hari.pilih(['Teh', 'Teh']);
    await uji.ketuk('Bayar');
    await uji.ketuk('20.000');
    printer.sebab = SebabGagalCetak.kertasHabis;
    await hari.selesaikan();
    expect(find.text('Kembalian'), findsOneWidget);
    await uji.ketuk('Cetak struk');
    expect(find.textContaining('notanya sudah tersimpan'), findsOneWidget);
    await uji.ketuk('Transaksi baru');
    expect(find.text('1 struk belum tercetak'), findsOneWidget);

    // Nota 2: QRIS. Nota 3: dua cara bayar.
    await hari.jual(['Beras'], cara: 'QRIS');
    await hari.pilih(['Teh', 'Beras']);
    await uji.ketuk('Bayar');
    await uji.ketuk('Bagi dua');
    for (final angka in ['8', '000']) {
      await uji.ketuk(angka, di: find.byType(PapanAngka));
    }
    await hari.selesaikan();
    await uji.ketuk('Transaksi baru');

    // Kertasnya sudah diganti.
    printer.sebab = null;
    await uji.ketuk('Lihat');
    await uji.ketuk('Cetak');
    expect(printer.kiriman, hasLength(1));
    expect(printer.terakhir, contains('Toko Kenanga'));
    expect(printer.terakhir, isNot(contains('CETAK ULANG')));
    expect(find.text('Tidak ada struk yang tertunda'), findsOneWidget);
    await uji.kembali();

    // Nota 4: kasbon dengan uang muka, pelanggannya baru.
    await hari.pilih(['Beras', 'Beras']);
    await uji.ketuk('Pelanggan');
    await hari.isi('Cari nama atau nomor HP', 'Bu Rina');
    await uji.ketuk('Tambah pelanggan');
    await uji.ketuk('Simpan', di: uji.dialog);
    await uji.ketuk('Bayar');
    await uji.ketuk('Kasbon');
    await hari.isi('Uang muka (boleh kosong)', '10000');
    await hari.selesaikan();
    await uji.ketuk('Transaksi baru');

    // Nota 5: diskon 10% dan pajak 11%.
    await hari.pilih(['Teh', 'Teh']);
    await uji.ketuk('Diskon');
    await hari.isi('Besar diskon (%)', '10');
    await uji.ketuk('Pakai diskon ini');
    await uji.ketuk('Pajak');
    await uji.ketuk('PPN', di: uji.dialog);
    await uji.ketuk('Bayar');
    await hari.selesaikan();
    expect(find.text(rp(9990)), findsWidgets);
    await uji.ketuk('Transaksi baru');

    // Dua pesanan ditahan, aplikasinya mati, lalu keduanya digabung.
    await hari.pilih(['Teh']);
    await hari.tahan('Bu Sri');
    await hari.pilih(['Teh', 'Beras']);
    await hari.tahan('Pak Budi');
    await uji.bukaLagi();
    if (find.text('Masuk').evaluate().isNotEmpty) {
      await hari.pin('2580');
      await uji.ketuk('Masuk');
      await uji.kabarHilang();
    }
    await hari.bukaPesanan();
    await uji.ketuk('Bu Sri');
    await uji.ketuk('Gabung dengan pesanan lain');
    await uji.ketuk('Pak Budi', di: uji.dialog);
    await uji.ketuk('Lanjut', di: uji.dialog);
    await uji.ketuk('Gabungkan 2 pesanan');
    await uji.kabarHilang();
    expect(await _stok(data), {'Teh': 15000, 'Beras': 6000});

    // Nota 6: satu Teh dipisah dan dibayar dulu. Nota 7: sisanya.
    await uji.ketuk('Bu Sri + Pak Budi');
    await uji.ketuk('Pisah nota');
    await hari.tanda('Tambah Teh');
    await uji.ketuk('Bayar yang dipilih');
    await hari.selesaikan();
    await uji.ketuk('Transaksi baru');
    if (find.byType(DrawerButton).evaluate().isEmpty) await uji.kembali();
    await hari.bukaPesanan();
    await uji.ketuk('Bu Sri + Pak Budi');
    await uji.ketuk('Buka pesanan');
    await uji.ketuk('Bayar');
    await hari.selesaikan();
    await uji.ketuk('Transaksi baru');
    expect(find.byTooltip('Pesanan tertahan'), findsOneWidget);

    // Nota 8 salah input, dibatalkan nota 9.
    await hari.jual(['Beras']);
    await hari.bukaNota('Nota 8');
    await uji.ketuk('Batalkan nota');
    await uji.ketuk('Salah input', di: uji.dialog);
    await uji.ketuk('Batalkan nota', di: uji.dialog);
    await uji.kabarHilang();
    expect(find.text('Pembatalan 9'), findsWidgets);
    await hari.kembaliKeKasir();

    // Nota 10: retur satu Teh dari nota 3. Uangnya kembali lewat cara
    // pertama dulu, yaitu tunai.
    await hari.bukaNota('Nota 3');
    await uji.ketuk('Retur atau tukar barang');
    await hari.tanda('Tambah Teh');
    await uji.ketuk('Barang rusak');
    await uji.ketuk('Simpan retur');
    await uji.kabarHilang();
    expect(find.text('Retur 10'), findsWidgets);
    await hari.kembaliKeKasir();

    // Nota 11 dan 12: Beras dari nota 2 ditukar Teh.
    await hari.bukaNota('Nota 2');
    await uji.ketuk('Retur atau tukar barang');
    await uji.ketuk('Pilih semua');
    await uji.ketuk('Pelanggan batal');
    await uji.ketuk('Tukar barang');
    await uji.kabarHilang();
    await hari.jual(['Teh']);

    // Kas keluar.
    await uji.ke('Shift Kasir');
    await uji.ketuk('Kas keluar', di: find.byType(Tombol));
    await hari.isi('Jumlah', '21000');
    await hari.isi('Keterangan', 'Beli galon');
    await uji.ketuk('Simpan', di: uji.dialog);
    await uji.kabarHilang();

    // Nota 13: Sari berjualan di laci yang sama.
    await hari.gantiKe('Sari', '7391');
    await uji.ke('Transaksi Kasir');
    await hari.jual(['Teh']);
    await uji.ke('Daftar Nota');
    expect(find.text('Nota 13'), findsOneWidget);
    expect(find.text('Nota 1'), findsNothing);
    await hari.gantiKe('Kasir Utama', '2580');

    // Malam: hitungannya cocok di layar, laci, stok, dan database.
    const omzet = 99990;
    const laci = 146990;
    await uji.ke('Shift Kasir');
    expect(find.text(rp(laci)), findsWidgets);
    await uji.ketuk('Tutup shift');
    await hari.isi('Uang yang ada di laci', '146000');
    expect(find.text('Kurang ${rp(990)}'), findsWidgets);
    await uji.ketuk('Tutup shift');
    await uji.ketuk('Ya, tutup shift');
    await uji.kabarHilang();
    await uji.kembali();

    final nota = await data.select(data.tabelNota).get();
    expect(
      [for (final n in nota) (n.nomorUrut, n.jenis, n.total)],
      [
        (1, JenisNota.jual, 10000),
        (2, JenisNota.jual, 15000),
        (3, JenisNota.jual, 20000),
        (4, JenisNota.jual, 30000),
        (5, JenisNota.jual, 9990),
        (6, JenisNota.jual, 5000),
        (7, JenisNota.jual, 20000),
        (8, JenisNota.jual, 15000),
        (9, JenisNota.batal, -15000),
        (10, JenisNota.retur, -5000),
        (11, JenisNota.retur, -15000),
        (12, JenisNota.jual, 5000),
        (13, JenisNota.jual, 5000),
      ],
    );
    expect(await _stok(data), {'Teh': 12000, 'Beras': 6000});
    expect(await _perJenis(data), {
      JenisBayar.tunai.kode: 67990,
      JenisBayar.qris.kode: 12000,
      JenisBayar.kasbon.kode: 20000,
    });
    final shift = await data.select(data.tabelShift).getSingle();
    expect((shift.seharusnya, shift.terhitung), (laci, 146000));
    expect(await _angka(data, 'SELECT sum(jumlah) FROM kasbon_catatan'), 20000);
    // 8 Teh dan 4 Beras yang benar-benar terjual.
    expect(
      await _angka(data, 'SELECT sum(modal) FROM nota_baris'),
      8 * 3000 + 4 * 12000,
    );
    expect(await yangTidakCocok(data), isEmpty);

    // Laporan.
    await uji.ke('Laporan');
    await uji.ketuk('Ringkasan Harian');
    hari
      ..nilai('Omzet', rp(omzet))
      ..nilai('Untung', rp(27000))
      ..nilai('Kasbon', rp(20000));
    await uji.kembali();

    // Cadangan ke file sungguhan.
    Future<void> tunggu() async {
      for (var i = 0; i < 20; i++) {
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 20)),
        );
        await tester.pump(const Duration(milliseconds: 30));
      }
    }

    Future<void> sampai(Finder dicari) async {
      for (var i = 0; i < 300 && dicari.evaluate().isEmpty; i++) {
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 20)),
        );
        await tester.pump(const Duration(milliseconds: 30));
      }
      expect(dicari, findsWidgets);
      await tester.pump(const Duration(milliseconds: 500));
    }

    await uji.ke('Pengaturan');
    await tester.ensureVisible(find.text('Cadangan'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cadangan'));
    await sampai(find.text('Simpan cadangan'));
    await tester.tap(find.text('Simpan cadangan'));
    await sampai(find.byType(TombolPin));
    for (final angka in '2580'.split('')) {
      await tester.tap(
        find.descendant(of: find.byType(TombolPin), matching: find.text(angka)),
      );
      await tester.pump(const Duration(milliseconds: 50));
    }
    await tester.tap(find.text('Lanjut'));
    await sampai(find.text('Simpan ke file'));
    await tester.tap(find.text('Simpan ke file'));
    await sampai(find.textContaining('Cadangan tersimpan.'));
    await uji.tutup();
    await tester.runAsync(data.close);
    final isiLama = (await tester.runAsync(
      () async => isiTabel(hpLama.database),
    ))!;

    // HP baru: dikembalikan, lalu langsung bisa jualan.
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          penyediaTempatCadangan.overrideWith((_) async => hpBaru),
          penyediaHash.overrideWithValue(const HashUji()),
          penyediaJendelaBerkas.overrideWithValue(jendela),
          penyediaBacaRuang.overrideWithValue(() async => null),
        ],
        child: const AplikasiKasir(Gerbang()),
      ),
    );
    Future<void> tekan(Finder apa, Finder lalu) async {
      await tester.ensureVisible(apa);
      await tester.pump(const Duration(milliseconds: 300));
      await tester.tap(apa);
      await sampai(lalu);
    }

    await sampai(find.text('Kembalikan dari cadangan'));
    await tekan(
      find.text('Kembalikan dari cadangan'),
      find.text('Pilih file cadangan'),
    );
    await tekan(find.text('Pilih file cadangan'), find.text('Pakai data ini'));
    expect(find.text('Toko Kenanga'), findsOneWidget);
    hari.nilai('Nota', '10');
    await tekan(find.text('Pakai data ini'), find.text('Siapa yang bertugas?'));
    await sampai(find.text('Sari'));
    await tekan(find.text('Sari'), find.byType(TombolPin));
    for (final angka in '7391'.split('')) {
      await tester.tap(
        find.descendant(of: find.byType(TombolPin), matching: find.text(angka)),
      );
      await tester.pump(const Duration(milliseconds: 50));
    }
    final teh = find.descendant(
      of: find.byType(DaftarBarangKasir),
      matching: find.text('Teh'),
    );
    await tekan(find.text('Masuk'), teh);
    // Keranjangnya masih dibaca dari file.
    await tunggu();
    await tekan(teh, find.text('Lanjut'));
    await tekan(find.text('Lanjut'), find.text('Bayar'));
    await tekan(find.text('Bayar'), find.text('Selesaikan'));
    await tekan(find.text('Selesaikan'), find.byType(LayarSelesai));
    expect(tester.takeException(), isNull);
    await tunggu();
    await tester.pumpWidget(const SizedBox());
    await tunggu();
    await tester.pump(const Duration(seconds: 6));

    // Semua nota lama utuh, dan yang baru menyambung.
    await tester.runAsync(() async {
      final data = dataUji(bukaFile(hpBaru.database));
      final semua = await data.select(data.tabelNota).get();
      expect(semua.take(13), nota);
      expect(semua, hasLength(14));
      // Nomor urut dihitung per perangkat. Nomor notanya tetap tidak kembar.
      expect((semua.last.nomorUrut, semua.last.total), (1, 5000));
      expect({for (final n in semua) n.nomor}, hasLength(14));
      // Shiftnya sudah ditutup, jadi nota ini tidak masuk laci mana pun.
      expect(semua.last.shiftId, isNull);
      expect(await _stok(data), {'Teh': 11000, 'Beras': 6000});
      expect(await _angka(data, 'SELECT sum(total) FROM nota'), omzet + 5000);
      expect(await yangTidakCocok(data), isEmpty);
      await data.close();
      final isiBaru = isiTabel(hpBaru.database);
      for (final tabel in ['nota_modal', 'kasbon_catatan', 'shift_kas']) {
        for (final b in isiLama[tabel]!) {
          expect(isiBaru[tabel], contains(equals(b)), reason: tabel);
        }
      }
    });
    semantik.dispose();
  });
}

/// Jendela file yang benar-benar menyalin filenya, seperti kartu memori yang
/// dipindahkan dari HP lama ke HP baru.
class _JendelaSalin extends JendelaUji {
  _JendelaSalin(this._file);

  final File _file;

  @override
  Future<bool> simpan(File asal, {required String nama}) async {
    await asal.copy(_file.path);
    return super.simpan(asal, nama: nama);
  }

  @override
  Future<bool> pilih(File tujuan) async {
    await _file.copy(tujuan.path);
    return super.pilih(tujuan);
  }
}

class _TanpaInternet extends HttpOverrides {
  @override
  HttpClient createHttpClient(SecurityContext? context) =>
      throw StateError('Aplikasi mencoba memakai internet.');
}
