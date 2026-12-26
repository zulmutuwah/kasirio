import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:flutter_test/flutter_test.dart';
import 'package:kasir/data/data_kasirio.dart';
import 'package:kasir/data/simpanan/simpanan_staf.dart';
import 'package:kasir/data/simpanan/umum.dart';
import 'package:kasir/data/tabel/staf.dart';

import '../alat_data.dart';

void main() {
  late TokoUji uji;
  late SimpananStaf simpanan;

  setUp(() async {
    uji = await TokoUji.buat();
    simpanan = SimpananStaf(uji.data);
  });

  Future<String> tambah(String nama, [Peran peran = Peran.kasir]) =>
      simpanan.tambah(uji.tempat, uji.pemilik, nama: nama, peran: peran);

  Future<List<Staf>> daftar() => simpanan.pantau(uji.tempat.usahaId).first;

  test('PIN pemilik wajib ada sebelum menambah staf', () async {
    await expectLater(
      tambah('Sari'),
      ditolak('Buat PIN pemilik dulu sebelum menambah staf.'),
    );
    await uji.isiPinPemilik();
    await tambah('Sari');
    expect(await uji.tindakan(), ['toko_dibuat', 'staf_ditambah']);
  });

  test('daftar: pemilik dulu, lalu menurut nama', () async {
    await uji.isiPinPemilik();
    await tambah('sari');
    await tambah('Dimas', Peran.adminStok);
    expect(
      [for (final s in await daftar()) s.nama],
      ['Kasir Utama', 'Dimas', 'sari'],
    );
  });

  test('hanya pemilik yang bisa mengubah staf', () async {
    await uji.isiPinPemilik();
    final sari = await tambah('Sari', Peran.pengelola);
    const pesan = 'Hanya pemilik yang bisa mengubah staf.';
    final olehSari = Pelaku(sari);

    await expectLater(
      simpanan.tambah(uji.tempat, olehSari, nama: 'Budi', peran: Peran.kasir),
      ditolak(pesan),
    );
    await expectLater(
      simpanan.ubah(
        uji.tempat,
        olehSari,
        sari,
        nama: 'Sari',
        peran: Peran.kasir,
      ),
      ditolak(pesan),
    );
    await expectLater(
      simpanan.aturAktif(uji.tempat, olehSari, sari, aktif: false),
      ditolak(pesan),
    );
    await expectLater(
      simpanan.hapus(uji.tempat, olehSari, sari),
      ditolak(pesan),
    );
  });

  test('staf bisa menambah kalau disetujui pemilik, dan tercatat', () async {
    await uji.isiPinPemilik();
    final sari = await tambah('Sari');
    await simpanan.tambah(
      uji.tempat,
      Pelaku(sari, disetujuiOleh: uji.pemilik.stafId),
      nama: 'Dimas',
      peran: Peran.kasir,
    );
    final catatan =
        await (uji.data.select(uji.data.tabelAktivitas)
              ..orderBy([(t) => OrderingTerm.desc(t.dibuatPada)])
              ..limit(1))
            .getSingle();
    expect(
      (catatan.stafId, catatan.disetujuiOleh, catatan.keterangan),
      (sari, uji.pemilik.stafId, 'Dimas, Kasir'),
    );
  });

  test('peran pemilik tidak bisa diberikan atau dilepas', () async {
    await uji.isiPinPemilik();
    final sari = await tambah('Sari');
    const pesan = 'Peran Pemilik tidak bisa diberikan atau diganti.';
    await expectLater(tambah('Budi', Peran.pemilik), ditolak(pesan));
    for (final (id, peran) in [
      (sari, Peran.pemilik),
      (uji.pemilik.stafId, Peran.kasir),
    ]) {
      await expectLater(
        simpanan.ubah(uji.tempat, uji.pemilik, id, nama: 'X', peran: peran),
        ditolak(pesan),
      );
    }
  });

  test('pemilik bisa mengganti namanya sendiri', () async {
    await simpanan.ubah(
      uji.tempat,
      uji.pemilik,
      uji.pemilik.stafId,
      nama: 'Bu Ratna',
      peran: Peran.pemilik,
    );
    expect((await daftar()).single.nama, 'Bu Ratna');
  });

  test('pemilik tidak bisa dinonaktifkan atau dihapus', () async {
    const pesan = 'Pemilik tidak bisa dinonaktifkan atau dihapus.';
    final id = uji.pemilik.stafId;
    await expectLater(
      simpanan.aturAktif(uji.tempat, uji.pemilik, id, aktif: false),
      ditolak(pesan),
    );
    await expectLater(
      simpanan.hapus(uji.tempat, uji.pemilik, id),
      ditolak(pesan),
    );
  });

  test('nonaktif, aktif lagi, lalu hapus', () async {
    await uji.isiPinPemilik();
    final sari = await tambah('Sari');
    Future<void> atur(bool aktif) =>
        simpanan.aturAktif(uji.tempat, uji.pemilik, sari, aktif: aktif);

    await atur(false);
    await atur(false);
    expect((await daftar()).last.aktif, isFalse);
    await atur(true);
    await simpanan.hapus(uji.tempat, uji.pemilik, sari);

    expect(await daftar(), hasLength(1));
    expect(await uji.tindakan(), [
      'toko_dibuat',
      'staf_ditambah',
      'staf_dinonaktifkan',
      'staf_diaktifkan',
      'staf_dihapus',
    ]);
    // Barisnya tetap ada, supaya nota lama masih menunjuk ke namanya.
    final semua = await uji.data.select(uji.data.tabelStaf).get();
    final terhapus = semua.singleWhere((s) => s.id == sari);
    expect((terhapus.nama, terhapus.aktif), ('Sari', false));
    expect(terhapus.dihapusPada, isNotNull);
    await expectLater(atur(true), ditolak('Staf tidak ditemukan.'));
  });
}
