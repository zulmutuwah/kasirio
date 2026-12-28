import 'package:flutter_test/flutter_test.dart';
import 'package:kasir/data/data_kasirio.dart';
import 'package:kasir/data/simpanan/pemeriksa_pin.dart';
import 'package:kasir/data/simpanan/simpanan_pin.dart';
import 'package:kasir/data/simpanan/simpanan_sesi.dart';
import 'package:kasir/data/simpanan/simpanan_staf.dart';
import 'package:kasir/data/simpanan/simpanan_toko.dart';
import 'package:kasir/data/simpanan/umum.dart';
import 'package:kasir/data/tabel/staf.dart';

import '../alat_data.dart';

void main() {
  late TokoUji uji;
  late SimpananSesi sesi;
  late SimpananStaf staf;
  late String sari;
  late DateTime jam;

  setUp(() async {
    jam = DateTime.utc(2026, 12, 26, 8);
    uji = await TokoUji.buat(() => jam);
    sesi = SimpananSesi(uji.data, hash: const HashUji());
    staf = SimpananStaf(uji.data, hash: const HashUji());
    await uji.isiPinPemilik();
    sari = await staf.tambah(
      uji.tempat,
      uji.pemilik,
      nama: 'Sari',
      peran: Peran.kasir,
      pin: '7391',
    );
  });

  Future<String?> petugas() async => (await sesi.pantau().first)?.id;
  Future<HasilPeriksa<Staf>> masuk(String? pin) =>
      sesi.masuk(uji.tempat, sari, pin: pin);

  test('pembuat toko langsung bertugas, lalu bisa dikunci', () async {
    expect(await petugas(), uji.pemilik.stafId);
    await sesi.kunci();
    expect(await petugas(), isNull);
  });

  test('masuk dengan PIN, dan tercatat', () async {
    await sesi.kunci();
    expect(await masuk('0000'), isA<TidakCocok>());
    expect(await petugas(), isNull);
    expect(await masuk('7391'), isA<Cocok<Staf>>());
    expect(await petugas(), sari);
    final catatan = await uji.data.select(uji.data.tabelAktivitas).get();
    expect(
      [
        for (final c in catatan)
          if (c.tindakan == 'kasir_masuk') c.stafId,
      ],
      [sari],
    );
  });

  test('yang punya PIN tidak bisa masuk tanpa PIN', () async {
    await sesi.kunci();
    await expectLater(masuk(null), ditolak('Isi PIN dulu.'));
    expect(await petugas(), isNull);
  });

  test('salah 5 kali tidak menghalangi orang lain', () async {
    for (var i = 0; i < 4; i++) {
      expect(await masuk('0000'), isA<TidakCocok>());
    }
    expect(await masuk('0000'), isA<HarusMenunggu>());
    expect(await masuk('7391'), isA<HarusMenunggu>());
    expect(await sesi.sisaTunggu(uji.pemilik.stafId), Duration.zero);
    jam = jam.add(lamaTungguPin);
    expect(await masuk('7391'), isA<Cocok<Staf>>());
  });

  test('PIN baru dari pemilik langsung bisa dipakai', () async {
    for (var i = 0; i < 5; i++) {
      await masuk('0000');
    }
    await staf.ubah(
      uji.tempat,
      uji.pemilik,
      sari,
      nama: 'Sari',
      peran: Peran.kasir,
      pin: '8264',
    );
    expect(await masuk('8264'), isA<Cocok<Staf>>());
    expect((await uji.tindakan()), contains('pin_staf_dibuat'));
  });

  test('staf yang dinonaktifkan keluar dan tidak bisa masuk', () async {
    await masuk('7391');
    await staf.aturAktif(uji.tempat, uji.pemilik, sari, aktif: false);
    expect(await petugas(), isNull);
    await expectLater(masuk('7391'), ditolak('Staf ini sudah tidak aktif.'));
  });

  group('jualan sebagai kasir', () {
    Future<String> jualan() => sesi.jualanSebagaiKasir(uji.tempat);
    Future<void> matikanSari() =>
        staf.aturAktif(uji.tempat, uji.pemilik, sari, aktif: false);

    test('membuat staf tanpa PIN, bertugas, dan tercatat', () async {
      await matikanSari();
      await sesi.kunci();
      expect(await jualan(), 'Kasir');
      final kasir = (await sesi.pantau().first)!;
      expect(
        (kasir.nama, kasir.peran, kasir.pinHash),
        ('Kasir', Peran.kasir, null),
      );
      final catatan = (await uji.data.select(uji.data.tabelAktivitas).get())
          .singleWhere((c) => c.tindakan == 'jualan_sebagai_kasir');
      expect((catatan.stafId, catatan.keterangan), (kasir.id, 'Kasir'));

      // Terkunci lagi: Kasir dipilih dari daftar, tidak dibuat dua kali.
      await sesi.kunci();
      await expectLater(
        jualan(),
        ditolak('Masih ada staf yang bisa jualan. Pilih namanya.'),
      );
      expect(await sesi.masuk(uji.tempat, kasir.id), isA<Cocok<Staf>>());
    });

    test('nama yang sudah dipakai diberi nomor', () async {
      await staf.ubah(
        uji.tempat,
        uji.pemilik,
        sari,
        nama: 'KASIR',
        peran: Peran.kasir,
      );
      await matikanSari();
      await sesi.kunci();
      expect(await jualan(), 'Kasir 2');
    });

    test('admin stok tidak bisa jualan, jadi tidak dihitung', () async {
      await staf.ubah(
        uji.tempat,
        uji.pemilik,
        sari,
        nama: 'Sari',
        peran: Peran.adminStok,
      );
      await sesi.kunci();
      expect(await jualan(), 'Kasir');
    });

    test('ditolak kalau ada staf, ada yang bertugas, atau tanpa PIN', () async {
      await sesi.kunci();
      await expectLater(
        jualan(),
        ditolak('Masih ada staf yang bisa jualan. Pilih namanya.'),
      );
      await matikanSari();
      await jualan();
      await expectLater(jualan(), ditolak('Masih ada yang bertugas.'));

      final baru = await TokoUji.buat();
      final sesiBaru = SimpananSesi(baru.data, hash: const HashUji());
      await sesiBaru.kunci();
      await expectLater(
        sesiBaru.jualanSebagaiKasir(baru.tempat),
        ditolak('Pemilik bisa masuk tanpa PIN.'),
      );
    });
  });

  test('PIN pemilik tidak bisa diganti lewat halaman staf', () async {
    await expectLater(
      staf.ubah(
        uji.tempat,
        uji.pemilik,
        uji.pemilik.stafId,
        nama: 'Kasir Utama',
        peran: Peran.pemilik,
        pin: '1357',
      ),
      ditolak('PIN pemilik diganti di halaman Profil dan PIN.'),
    );
    final pin = SimpananPin(uji.data, hash: const HashUji());
    expect((await pin.pemilik(uji.tempat)).pinHash, 'hash karangan');
  });

  test('nama staf tidak boleh sama, PIN harus sah', () async {
    Future<String> tambah(String nama, String? pin) => staf.tambah(
      uji.tempat,
      uji.pemilik,
      nama: nama,
      peran: Peran.kasir,
      pin: pin,
    );
    await expectLater(
      tambah(' sari ', null),
      ditolak('Nama ini sudah dipakai.'),
    );
    await expectLater(
      tambah('Dimas', '12'),
      ditolak('PIN harus 4 sampai 6 angka.'),
    );
    await staf.hapus(uji.tempat, uji.pemilik, sari);
    await tambah('Sari', null);
  });

  test('kasir tidak bisa mengubah toko', () async {
    final simpanan = SimpananToko(uji.data);
    const isi = IsiToko(nama: 'Toko Melati');
    await expectLater(
      simpanan.ubah(uji.tempat, Pelaku(sari), isi),
      ditolak('Anda belum punya izin mengubah pengaturan toko.'),
    );
    await simpanan.ubah(
      uji.tempat,
      Pelaku(sari, disetujuiOleh: uji.pemilik.stafId),
      isi,
    );
  });
}
