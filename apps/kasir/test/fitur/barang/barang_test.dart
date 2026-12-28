import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:flutter_test/flutter_test.dart';
import 'package:inti_dart/inti_dart.dart';
import 'package:kasir/data/data_kasirio.dart';
import 'package:kasir/data/metode_modal.dart';
import 'package:kasir/data/tabel/stok.dart';
import 'package:kasir/data/tabel/umum.dart';
import 'package:kasir/tampilan/tampilan.dart';
import 'package:material_ui/material_ui.dart';

import '../../alat.dart';
import '../../data/alat_barang.dart';
import 'alat_layar_barang.dart';

void main() {
  setUpAll(muatHuruf);

  testWidgets('tambah barang pertama, lengkap dengan stok awal', (
    tester,
  ) async {
    final uji = await LayarUji.buka(tester);
    await uji.manajemen('Barang dan Jasa');
    expect(find.text('Belum ada barang'), findsOneWidget);
    await uji.ketuk('Tambah barang');

    await uji.ketuk('Simpan');
    expect(find.text('Isi nama barang dulu.'), findsOneWidget);
    expect(find.text('Isi harga jual dulu.'), findsOneWidget);

    await uji.isi('Nama barang', 'Gula Pasir');
    await uji.isi('Stok yang ada sekarang', '2.5');
    await uji.isi('Harga jual per Pcs', '14000');
    await uji.ketuk('Simpan');
    expect(
      find.text('Isi harga beli untuk stok yang ada. Isi 0 kalau gratis.'),
      findsOneWidget,
    );
    expect(uji.nilai('Stok yang ada sekarang'), '2,5');
    expect(uji.nilai('Harga jual per Pcs'), '14.000');

    // Persen untung mengisi harga jual, dan sebaliknya.
    await uji.isi('Harga beli per Pcs', '12500');
    await tester.pump();
    expect(uji.nilai('Untung dari modal (boleh kosong)'), '12');
    await uji.isi('Untung dari modal (boleh kosong)', '25');
    await tester.pump();
    expect(uji.nilai('Harga jual per Pcs'), '15.700');
    await uji.isi('Harga jual per Pcs', '12000');
    await tester.pump();
    expect(find.textContaining('setiap penjualan rugi'), findsOneWidget);
    await uji.isi('Harga jual per Pcs', '15000');

    await uji.ketuk('Tanpa kategori');
    await uji.ketuk('Kategori baru');
    await uji.isi('Nama kategori', 'Sembako');
    await uji.ketuk('Simpan', di: uji.dialog);
    expect(find.text('Sembako'), findsOneWidget);
    await uji.ketuk('Pcs', di: find.byType(IsianDropdown<String>));
    await uji.ketuk('Kg');
    await uji.ketuk('Simpan');

    expect(find.text('Gula Pasir disimpan.'), findsOneWidget);
    expect(find.text('A1-0001, Sembako'), findsOneWidget);
    expect(find.text('2,5 Kg'), findsOneWidget);
    final barang = await uji.data.select(uji.data.tabelBarang).getSingle();
    expect((barang.hargaBeli, barang.hargaJual), (12500, 15000));
    final lapisan = await uji.data
        .select(uji.data.tabelStokLapisan)
        .getSingle();
    expect((lapisan.sisa, lapisan.nilaiSisa), (2500, 31250));
    await uji.tutup();
  });

  testWidgets('simpan, tambah lagi mempertahankan satuan', (tester) async {
    final uji = await LayarUji.buka(tester);
    await uji.manajemen('Barang dan Jasa');
    await uji.ketuk('Tambah barang');
    await uji.ketuk('Jasa atau tanpa stok');
    expect(find.text('Stok yang ada sekarang'), findsNothing);
    await uji.ketuk('Pcs', di: find.byType(IsianDropdown<String>));
    await uji.ketuk('Satuan lain');
    await uji.isi('Nama satuan', 'Lembar');
    await uji.ketuk('Pakai satuan ini');
    await uji.isi('Nama barang', 'Fotokopi');
    await uji.isi('Harga jual per Lembar', '500');
    await uji.ketuk('Simpan, tambah lagi');
    expect(uji.nilai('Nama barang'), '');
    await uji.isi('Nama barang', 'fotokopi');
    await uji.isi('Harga jual per Lembar', '500');
    await uji.ketuk('Simpan');
    expect(find.text('Barang dengan nama ini sudah ada.'), findsOneWidget);

    // Yang belum disimpan tidak hilang begitu saja.
    await uji.kembali();
    expect(find.text('Perubahan belum disimpan'), findsOneWidget);
    await uji.ketuk('Buang perubahan');
    expect(find.text('Tanpa stok'), findsOneWidget);
    await uji.tutup();
  });

  testWidgets('ubah stok: datang, kurangi, dan samakan', (tester) async {
    final uji = await LayarUji.buka(tester);
    final id = await uji.barang('Gula', hargaBeli: 100, stok: 5000);
    await uji.manajemen('Manajemen Stok');
    expect(find.text('Semua (1)'), findsOneWidget);

    await uji.ketuk('Gula');
    await uji.isi('Jumlah', '3');
    await tester.pump();
    expect(find.text('Stok menjadi 8 Pcs.'), findsOneWidget);
    await uji.ketuk('Simpan', di: uji.dialog);
    expect(find.text('Isi harga beli barang yang datang.'), findsOneWidget);
    await uji.isi('Harga beli per Pcs', '200');
    await uji.ketuk('Simpan', di: uji.dialog);
    expect(find.text('8 Pcs'), findsOneWidget);

    await uji.ketuk('Gula');
    await uji.ketuk('Kurangi');
    await uji.isi('Jumlah', '9');
    await uji.ketuk('Simpan', di: uji.dialog);
    expect(find.text('Pilih alasannya dulu.'), findsOneWidget);
    await uji.ketuk('Pilih alasan');
    await uji.ketuk('Rusak');
    await uji.ketuk('Simpan', di: uji.dialog);
    expect(find.textContaining('Stok tercatat 8 Pcs. Pakai'), findsOneWidget);
    await uji.isi('Jumlah', '1');
    await uji.ketuk('Simpan', di: uji.dialog);
    expect(find.text('7 Pcs'), findsOneWidget);

    // Terjual satu selagi menghitung rak.
    await uji.ketuk('Gula');
    await uji.ketuk('Samakan');
    await uji.isi('Hitungan di rak', '7');
    await uji.kerjakan(uji.toko.jual(id, 1000));
    await tester.pumpAndSettle();
    await uji.isi('Hitungan di rak', '8');
    await uji.ketuk('Simpan', di: uji.dialog);
    expect(find.textContaining('baru berubah menjadi 6 Pcs'), findsOneWidget);
    await uji.isi('Hitungan di rak', '6,5');
    await uji.ketuk('Simpan', di: uji.dialog);
    expect(find.text('6,5 Pcs'), findsOneWidget);
    expect(await uji.kerjakan(uji.toko.stokCocok()), isTrue);
    await uji.tutup();
  });

  testWidgets('saring stok menipis dan habis', (tester) async {
    final uji = await LayarUji.buka(tester);
    await uji.barang('Beras', stok: 9000, minimum: 10000);
    await uji.barang('Gula', stok: 20000, minimum: 10000);
    await uji.barang('Kopi');
    await uji.barang('Fotokopi', dihitung: false);
    await uji.menu('Manajemen');
    expect(find.text('2 perlu diisi'), findsOneWidget);
    expect(find.text('4 barang'), findsOneWidget);
    await uji.ketuk('Manajemen Stok');
    expect(find.text('Fotokopi'), findsNothing);
    await uji.ketuk('Menipis (1)');
    expect(find.text('Beras'), findsOneWidget);
    expect(find.text('Gula'), findsNothing);
    await uji.ketuk('Habis (1)');
    expect(find.text('Kopi'), findsOneWidget);
    await uji.tutup();
  });

  testWidgets('pemilik membetulkan harga beli dengan PIN', (tester) async {
    final uji = await LayarUji.buka(tester);
    final id = await uji.barang('Gula', hargaBeli: 100, stok: 10000);
    await uji.kerjakan(uji.toko.datang(id, 10000, 200));
    await uji.manajemen('Barang dan Jasa');
    await uji.ketuk('Gula');
    expect(find.text('Rp\u00a0150'), findsOneWidget);
    final tombol = find.text('Ubah harga').first;
    await tester.ensureVisible(tombol);
    await tester.tap(tombol);
    await tester.pumpAndSettle();
    await uji.isi('Harga beli per Pcs', '120');
    await uji.ketuk('Simpan', di: uji.dialog);
    await uji.ketikPin('2580');
    await uji.ketuk('Lanjut');
    expect(find.text('Harga beli diperbaiki.'), findsOneWidget);
    expect(find.text('Rp\u00a0160'), findsOneWidget);
    expect(
      await uji.kerjakan(uji.toko.tindakan()),
      contains('harga_beli_diperbaiki'),
    );
    await uji.tutup();
  });

  testWidgets('hapus barang bisa diurungkan', (tester) async {
    final uji = await LayarUji.buka(tester);
    await uji.barang('Gula');
    await uji.manajemen('Barang dan Jasa');
    await uji.ketuk('Gula');
    await uji.ketuk('Hapus barang');
    await uji.ketuk('Hapus barang', di: uji.dialog);
    expect(find.text('Gula'), findsNothing);
    await uji.ketuk('Urungkan');
    expect(find.text('Gula'), findsOneWidget);
    await uji.tutup();
  });

  testWidgets('riwayat stok disaring masuk dan keluar', (tester) async {
    final uji = await LayarUji.buka(tester);
    final id = await uji.barang('Gula', stok: 5000);
    await uji.kerjakan(uji.toko.jual(id, 7000));
    await uji.manajemen('Barang dan Jasa');
    await uji.ketuk('Gula');
    expect(find.text('Habis'), findsOneWidget);
    await uji.ketuk('Riwayat stok');
    expect(find.text('-7 Pcs'), findsOneWidget);
    expect(find.text('Stok -2'), findsOneWidget);
    await uji.ketuk('Masuk');
    expect(find.text('Terjual'), findsNothing);
    expect(find.text('+5 Pcs'), findsOneWidget);
    await uji.tutup();
  });

  testWidgets('kategori diubah, dan dihapus dengan memindahkan barangnya', (
    tester,
  ) async {
    final uji = await LayarUji.buka(tester);
    await uji.manajemen('Kategori Barang');
    for (final nama in ['Minuman', 'Makanan']) {
      await uji.ketuk('Tambah kategori');
      await uji.isi('Nama kategori', nama);
      await uji.ketuk('Simpan', di: uji.dialog);
      await uji.kabarHilang();
    }
    final semua = await uji.data.select(uji.data.tabelKategori).get();
    final minuman = semua.firstWhere((k) => k.nama == 'Minuman').id;
    final id = await uji.barang('Teh', kategoriId: minuman);
    await tester.pumpAndSettle();
    await uji.ketuk('Minuman');
    await uji.isi('Nama kategori', 'makanan');
    await uji.ketuk('Simpan', di: uji.dialog);
    expect(find.text('Kategori ini sudah ada.'), findsOneWidget);
    await uji.ketuk('Hapus kategori');
    expect(
      find.text('1 barang di kategori ini tidak ikut dihapus.'),
      findsOneWidget,
    );
    await uji.ketuk('Tanpa kategori');
    await uji.ketuk('Makanan', di: uji.dialog);
    await uji.ketuk('Hapus kategori');
    expect(find.text('1 barang'), findsOneWidget);
    expect(
      (await uji.kerjakan(uji.toko.rincian(id))).kategori?.nama,
      'Makanan',
    );
    await uji.tutup();
  });

  testWidgets('pemilik tanpa PIN: harga beli dan metode cukup dikonfirmasi', (
    tester,
  ) async {
    final uji = await LayarUji.buka(tester, pin: false);
    final id = await uji.barang('Gula', hargaBeli: 100, stok: 10000);
    await uji.manajemen('Barang dan Jasa');
    await uji.ketuk('Gula');
    await uji.ketuk('Ubah harga');
    await uji.isi('Harga beli per Pcs', '120');
    await uji.ketuk('Simpan', di: uji.dialog);
    expect(find.text('Ubah harga beli?'), findsOneWidget);
    expect(find.text('Buat PIN pemilik'), findsNothing);
    await uji.ketuk('Ubah harga beli', di: find.byType(Tombol));
    expect(find.text('Harga beli diperbaiki.'), findsOneWidget);
    expect(
      (await uji.kerjakan(uji.toko.rincian(id))).lapisan.single.hargaBeli,
      120,
    );
    await uji.kabarHilang();

    await uji.kembali();
    await uji.kembali();
    await uji.menu('Pengaturan');
    await uji.ketuk('Metode Modal');
    await uji.ketuk('Barang lama dulu');
    await uji.ketuk('Pakai Barang lama dulu');
    await tester.tap(find.byTooltip('Tutup'));
    await tester.pumpAndSettle();
    expect(find.text('Rata-rata (dipakai)'), findsOneWidget);
    await uji.ketuk('Pakai Barang lama dulu');
    await uji.ketuk('Ganti metode');
    expect(find.text('Barang lama dulu (dipakai)'), findsOneWidget);
    await uji.tutup();
  });

  testWidgets('ganti metode modal meminta PIN', (tester) async {
    final uji = await LayarUji.buka(tester);
    await uji.ketuk('Metode Modal');
    expect(find.text('Rata-rata (dipakai)'), findsOneWidget);
    expect(find.text('Rp\u00a0110.000'), findsOneWidget);
    await uji.ketuk('Barang lama dulu');
    expect(find.text('Rp\u00a0100.000'), findsOneWidget);
    await uji.ketuk('Pakai Barang lama dulu');
    await uji.ketikPin('2580');
    await uji.ketuk('Lanjut');
    expect(find.text('Barang lama dulu (dipakai)'), findsOneWidget);
    expect(
      await uji.kerjakan(uji.toko.stokToko.metode(uji.toko.tempat)),
      MetodeToko.lamaDulu,
    );
    await uji.tutup();
  });

  testWidgets('kasir hanya melihat, tanpa harga beli', (tester) async {
    final uji = await LayarUji.buka(tester);
    await uji.barang('Gula', hargaBeli: 777, stok: 5000);
    await uji.sebagai('Sari');
    expect(find.text('Metode Modal'), findsNothing);
    await uji.manajemen('Manajemen Stok');
    expect(find.textContaining('Modal'), findsNothing);
    await uji.ketuk('Gula');
    expect(find.text('Rincian Barang'), findsOneWidget);
    expect(find.text('5 Pcs'), findsOneWidget);
    uji.tidakAdaModal();
    for (final tombol in ['Ubah stok', 'Ubah barang', 'Hapus barang']) {
      expect(find.text(tombol), findsNothing);
    }
    await uji.kembali();
    await uji.kembali();
    await uji.ketuk('Barang dan Jasa');
    expect(find.text('Tambah barang'), findsNothing);
    await uji.kembali();
    await uji.ketuk('Kategori Barang');
    expect(find.text('Tambah kategori'), findsNothing);
    await uji.tutup();
  });

  testWidgets('admin stok mengubah stok dan barang, tanpa harga beli', (
    tester,
  ) async {
    final uji = await LayarUji.buka(tester);
    final id = await uji.barang('Gula', hargaBeli: 777, stok: 5000);
    await uji.sebagai('Sari', tugas: 'Admin stok');
    await uji.manajemen('Barang dan Jasa');
    await uji.ketuk('Gula');
    uji.tidakAdaModal();
    expect(find.text('Hapus barang'), findsNothing);
    await uji.ketuk('Ubah stok');
    uji.tidakAdaModal();
    await uji.isi('Jumlah', '1');
    await uji.isi('Harga beli per Pcs', '900');
    await uji.ketuk('Simpan', di: uji.dialog);
    expect(find.text('6 Pcs'), findsOneWidget);
    await uji.kabarHilang();
    await uji.ketuk('Ubah barang');
    uji.tidakAdaModal();
    await uji.isi('Harga jual per Pcs', '2000');
    await uji.ketuk('Simpan');
    final barang = (await uji.kerjakan(uji.toko.rincian(id))).barang;
    expect((barang.hargaBeli, barang.hargaJual), (900, 2000));
    await uji.tutup();
  });

  testWidgets('pengelola melihat modal, tetapi tidak mengubahnya', (
    tester,
  ) async {
    final uji = await LayarUji.buka(tester);
    await uji.barang('Gula', hargaBeli: 777, stok: 5000);
    await uji.sebagai('Sari', tugas: 'Pengelola');
    await uji.menu('Pengaturan');
    await uji.ketuk('Metode Modal');
    await uji.ketuk('Barang lama dulu');
    expect(find.text('Pakai Barang lama dulu'), findsNothing);
    expect(find.textContaining('Hanya pemilik'), findsOneWidget);
    await uji.kembali();
    await uji.manajemen('Barang dan Jasa');
    await uji.ketuk('Gula');
    expect(find.textContaining('777'), findsWidgets);
    expect(find.text('Ubah harga'), findsNothing);
    expect(find.text('Hapus barang'), findsOneWidget);
    await uji.tutup();
  });

  testWidgets('5.000 barang: hanya yang terlihat yang dibuat', (tester) async {
    final uji = await LayarUji.buka(tester);
    final data = uji.data;
    final waktu = data.sekarang();
    await data.batch((b) {
      b.insertAll(data.tabelBarang, [
        for (var i = 0; i < 5000; i++)
          TabelBarangCompanion.insert(
            id: idBaru(),
            usahaId: uji.toko.tempat.usahaId,
            nama: 'Barang ${'$i'.padLeft(4, '0')}',
            kode: 'C-$i',
            satuan: 'Pcs',
            hargaJual: 1000,
            stokDihitung: const Value(true),
            dibuatPada: waktu,
            diubahPada: waktu,
          ),
      ]);
    });
    final jam = Stopwatch()..start();
    await uji.manajemen('Barang dan Jasa');
    expect(find.text('Barang 0000'), findsOneWidget);
    expect(
      find.textContaining(RegExp(r'^Barang \d')).evaluate().length,
      lessThan(30),
    );
    await tester.enterText(find.byType(TextField), '4999');
    await tester.pumpAndSettle();
    expect(find.text('Barang 4999'), findsOneWidget);
    await tester.enterText(find.byType(TextField), '');
    await tester.pumpAndSettle();
    // Sambungannya dimuat sendiri saat digeser.
    final daftar = find.byType(CustomScrollView);
    for (var i = 0; i < 20; i++) {
      await tester.drag(daftar, const Offset(0, -600));
      await tester.pumpAndSettle();
    }
    expect(find.textContaining(RegExp(r'^Barang 01\d\d$')), findsWidgets);
    expect(jam.elapsed, lessThan(const Duration(seconds: 15)));
    await uji.tutup();
  });

  for (final (nama, ukuran) in ukuranLayar) {
    for (final skala in [1.0, 1.5]) {
      testWidgets('muat di $nama, huruf ${skala}x', (tester) async {
        aturLayar(tester, ukuran, skala: skala);
        final uji = await LayarUji.buka(tester);
        final id = await uji.barang(
          'Minyak goreng kemasan isi ulang dua liter',
          hargaBeli: 31500,
          hargaJual: 1234500,
          stok: 1250500,
          minimum: 2000000,
        );
        await uji.kerjakan(uji.toko.datang(id, 24000, 32000));
        await uji.kerjakan(
          uji.toko.stokToko.kurangi(
            uji.toko.tempat,
            uji.toko.pemilik,
            id,
            jumlah: Jumlah(1500),
            alasan: AlasanStok.dipakaiSendiri,
            catatan: 'Dipakai untuk masak pesanan makan siang pegawai',
          ),
        );
        const barang = 'Minyak goreng kemasan isi ulang dua liter';
        await uji.manajemen('Manajemen Stok');
        await uji.ketuk(barang);
        for (final cara in ['Kurangi', 'Samakan', 'Tambah']) {
          await uji.ketuk(cara);
        }
        await tester.tap(find.byTooltip('Tutup'));
        await tester.pumpAndSettle();
        await uji.kembali();
        await uji.ketuk('Barang dan Jasa');
        await uji.ketuk('Urut: nama');
        await uji.ketuk('Lihat barang');
        await uji.ketuk(barang);
        await uji.ketuk('Riwayat stok');
        await uji.ketuk('Ubah barang');
        await uji.ketuk('Isian lain');
        await uji.ketuk('Persen');
        await uji.ketuk('Pcs', di: find.byType(IsianDropdown<String>));
        expect(tester.takeException(), isNull);
        await uji.tutup();
      });
    }
  }
}
