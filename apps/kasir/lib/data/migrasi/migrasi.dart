import 'package:drift/drift.dart';

import '../data_kasirio.dart';
import '../tabel/pembayaran.dart';
import '../tabel/shift.dart';
import '../tabel/umum.dart';
import 'versi_tabel.dart';

/// Memperbarui data dari versi tabel sebelumnya.
///
/// Semuanya dalam satu transaksi: kalau gagal di tengah, data lama tetap utuh
/// dan pembaruan diulang saat aplikasi dibuka lagi.
///
/// Setiap langkah memakai bentuk tabel di `versi_tabel.dart`, bukan yang
/// terbaru, supaya tidak ikut berubah bersama versi berikutnya.
Future<void> perbaruiTabel(DataKasirio data, Migrator m, int dari, int ke) =>
    data.transaction(
      () => stepByStep(from1To2: (m, skema) => _keVersi2(data, m, skema))(
        m,
        dari,
        ke,
      ),
    );

/// Tabel jualan, beserta cara bayar bawaan dan laci pertama untuk toko yang sudah ada.
Future<void> _keVersi2(DataKasirio data, Migrator m, Schema2 skema) async {
  final sudahAda = {
    for (final baris
        in await data.customSelect('SELECT name FROM sqlite_schema').get())
      baris.read<String>('name'),
  };
  for (final isi in skema.entities) {
    if (!sudahAda.contains(isi.entityName)) await m.create(isi);
  }

  final waktu = const PengubahWaktu().toSql(data.sekarang());
  // Aplikasi bisa mati tepat sebelum nomor versinya tersimpan. Langkah ini lalu
  // diulang, jadi yang sudah ada dilewati.
  final semuaToko = await data
      .customSelect(
        'SELECT id, usaha_id FROM toko '
        'WHERE id NOT IN (SELECT toko_id FROM cara_bayar)',
      )
      .get();
  for (final toko in semuaToko) {
    for (final (urutan, jenis) in JenisBayar.bawaan.indexed) {
      await data
          .into(skema.caraBayar)
          .insert(
            RawValuesInsertable({
              'id': Variable(idBaru()),
              'dibuat_pada': Variable(waktu),
              'diubah_pada': Variable(waktu),
              'usaha_id': Variable(toko.read<String>('usaha_id')),
              'toko_id': Variable(toko.read<String>('id')),
              'jenis': Variable(jenis.kode),
              'nama': Variable(jenis.nama),
              'urutan': Variable(urutan),
            }),
          );
    }
  }
  final tanpaLaci = await data
      .customSelect(
        'SELECT id, usaha_id FROM toko '
        'WHERE id NOT IN (SELECT toko_id FROM laci)',
      )
      .get();
  for (final toko in tanpaLaci) {
    await data
        .into(skema.laci)
        .insert(
          RawValuesInsertable({
            'id': Variable(idBaru()),
            'dibuat_pada': Variable(waktu),
            'diubah_pada': Variable(waktu),
            'usaha_id': Variable(toko.read<String>('usaha_id')),
            'toko_id': Variable(toko.read<String>('id')),
            'nama': const Variable(namaLaciPertama),
          }),
        );
  }
}
