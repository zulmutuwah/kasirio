import 'package:drift/drift.dart';

import '../data_kasirio.dart';
import '../izin.dart';
import '../tabel/shift.dart';
import '../tabel/staf.dart';
import '../tabel/umum.dart';
import '../tabel/usaha.dart';
import 'simpanan_aktivitas.dart';
import 'simpanan_cara_bayar.dart';
import 'umum.dart';

/// Nama pemilik sebelum diganti di Profil.
const namaPemilikAwal = 'Kasir Utama';

/// Kode perangkat pertama sebuah toko.
const kodePerangkatPertama = 'A1';

/// Isian halaman Toko.
class IsiToko {
  const IsiToko({
    required this.nama,
    this.telepon,
    this.alamat,
    this.kota,
    this.motto,
    this.penanggungJawab,
    this.jenis,
  });

  final String nama;
  final String? telepon;
  final String? alamat;
  final String? kota;
  final String? motto;
  final String? penanggungJawab;
  final JenisUsaha? jenis;
}

class SimpananToko {
  SimpananToko(this._data) : _aktivitas = SimpananAktivitas(_data);

  final DataKasirio _data;
  final SimpananAktivitas _aktivitas;

  /// Kosong kalau toko belum dibuat di perangkat ini.
  Future<Tempat?> tempat() async {
    final perangkat = await _perangkatIni().getSingleOrNull();
    if (perangkat == null) return null;
    return Tempat(
      usahaId: perangkat.usahaId,
      tokoId: perangkat.tokoId,
      perangkatId: perangkat.id,
    );
  }

  Selectable<Perangkat> _perangkatIni() {
    final p = _data.tabelPerangkat;
    final ini = _data.tabelPerangkatIni;
    return (_data.select(p).join([
      innerJoin(ini, ini.perangkatId.equalsExp(p.id), useColumns: false),
    ])).map((baris) => baris.readTable(p));
  }

  Stream<Toko?> pantau(String tokoId) => (_data.select(
    _data.tabelToko,
  )..where((t) => t.id.equals(tokoId))).watchSingleOrNull();

  Future<Usaha> usaha(Tempat tempat) => (_data.select(
    _data.tabelUsaha,
  )..where((t) => t.id.equals(tempat.usahaId))).getSingle();

  Future<Toko> toko(Tempat tempat) => (_data.select(
    _data.tabelToko,
  )..where((t) => t.id.equals(tempat.tokoId))).getSingle();

  /// Membuat usaha, toko, perangkat ini, pemilik, cara bayar bawaan, dan laci
  /// pertamanya sekaligus.
  Future<Tempat> buat({
    required String nama,
    JenisUsaha? jenis,
    String? telepon,
    String? alamat,
  }) {
    final namaToko = wajibDiisi(nama, 'Isi nama toko dulu.');
    return _data.transaction(() async {
      if (await tempat() != null) {
        throw const TidakBisaDisimpan('Toko sudah ada di perangkat ini.');
      }
      final waktu = _data.sekarang();
      final baru = Tempat(
        usahaId: idBaru(),
        tokoId: idBaru(),
        perangkatId: idBaru(),
      );
      final pemilikId = idBaru();

      await _data
          .into(_data.tabelUsaha)
          .insert(
            TabelUsahaCompanion.insert(
              id: baru.usahaId,
              nama: namaToko,
              jenis: Value(jenis),
              dibuatPada: waktu,
              diubahPada: waktu,
            ),
          );
      await _data
          .into(_data.tabelToko)
          .insert(
            TabelTokoCompanion.insert(
              id: baru.tokoId,
              usahaId: baru.usahaId,
              nama: namaToko,
              telepon: Value(bolehKosong(telepon)),
              alamat: Value(bolehKosong(alamat)),
              dibuatPada: waktu,
              diubahPada: waktu,
            ),
          );
      await _data
          .into(_data.tabelPerangkat)
          .insert(
            TabelPerangkatCompanion.insert(
              id: baru.perangkatId,
              usahaId: baru.usahaId,
              tokoId: baru.tokoId,
              kode: kodePerangkatPertama,
              nama: 'Perangkat $kodePerangkatPertama',
              dibuatPada: waktu,
              diubahPada: waktu,
            ),
          );
      await _data
          .into(_data.tabelStaf)
          .insert(
            TabelStafCompanion.insert(
              id: pemilikId,
              usahaId: baru.usahaId,
              nama: namaPemilikAwal,
              peran: Peran.pemilik,
              dibuatPada: waktu,
              diubahPada: waktu,
            ),
          );
      // Pembuat toko langsung bertugas.
      await _data
          .into(_data.tabelPerangkatIni)
          .insert(
            TabelPerangkatIniCompanion.insert(
              id: const Value(1),
              perangkatId: baru.perangkatId,
              stafId: Value(pemilikId),
            ),
          );
      await SimpananCaraBayar(_data).isiBawaan(baru);
      await _data
          .into(_data.tabelLaci)
          .insert(
            TabelLaciCompanion.insert(
              id: idBaru(),
              usahaId: baru.usahaId,
              tokoId: baru.tokoId,
              nama: namaLaciPertama,
              dibuatPada: waktu,
              diubahPada: waktu,
            ),
          );
      await _aktivitas.catat(
        baru,
        Pelaku(pemilikId),
        Tindakan.tokoDibuat,
        keterangan: namaToko,
      );
      return baru;
    });
  }

  /// Menyimpan isian halaman Toko. Kalau tidak ada yang berubah, tidak dicatat.
  Future<void> ubah(Tempat tempat, Pelaku pelaku, IsiToko isi) {
    final nama = wajibDiisi(isi.nama, 'Isi nama toko dulu.');
    return _data.transaction(() async {
      await _pastikanBoleh(tempat, pelaku);
      final lama = await toko(tempat);
      final usahaLama = await usaha(tempat);
      final baru = lama.copyWith(
        nama: nama,
        telepon: Value(bolehKosong(isi.telepon)),
        alamat: Value(bolehKosong(isi.alamat)),
        kota: Value(bolehKosong(isi.kota)),
        motto: Value(bolehKosong(isi.motto)),
        penanggungJawab: Value(bolehKosong(isi.penanggungJawab)),
      );
      final usahaBaru = usahaLama.copyWith(jenis: Value(isi.jenis));
      if (baru == lama && usahaBaru == usahaLama) return;

      final waktu = _data.sekarang();
      if (baru != lama) {
        await _data
            .update(_data.tabelToko)
            .replace(baru.copyWith(diubahPada: waktu));
      }
      if (usahaBaru != usahaLama) {
        await _data
            .update(_data.tabelUsaha)
            .replace(usahaBaru.copyWith(diubahPada: waktu));
      }
      // Isinya tidak ikut dicatat, hanya bagian yang berubah.
      final bagian = [
        if (baru.nama != lama.nama) 'nama',
        if (baru.telepon != lama.telepon) 'nomor HP',
        if (baru.alamat != lama.alamat) 'alamat',
        if (baru.kota != lama.kota) 'kota',
        if (baru.motto != lama.motto) 'motto',
        if (baru.penanggungJawab != lama.penanggungJawab) 'nama pemilik',
        if (usahaBaru != usahaLama) 'jenis usaha',
      ];
      await _aktivitas.catat(
        tempat,
        pelaku,
        Tindakan.tokoDiubah,
        keterangan: bagian.join(', '),
      );
    });
  }

  Future<void> _pastikanBoleh(Tempat tempat, Pelaku pelaku) async {
    final staf =
        await (_data.select(_data.tabelStaf)..where(
              (t) =>
                  t.usahaId.equals(tempat.usahaId) &
                  t.id.isIn([pelaku.stafId, ?pelaku.disetujuiOleh]) &
                  t.aktif.equals(true) &
                  t.dihapusPada.isNull(),
            ))
            .get();
    if (!staf.any((s) => s.peran.bolehUbahToko)) {
      throw const TidakBisaDisimpan(
        'Anda belum punya izin mengubah pengaturan toko.',
      );
    }
  }
}
