import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:kasir/data/data_kasirio.dart';
import 'package:kasir/data/simpanan/simpanan_keranjang.dart';
import 'package:kasir/data/simpanan/simpanan_toko.dart';
import 'package:kasir/data/simpanan/umum.dart';
import 'package:kasir/data/tabel/pesanan.dart';
import 'package:kasir/data/tabel/umum.dart';

import '../alat_data.dart';
import '../alat_jualan.dart';

void main() {
  late TokoUji toko;
  late DataKasirio data;
  late SimpananKeranjang simpanan;

  setUp(() async {
    toko = await TokoUji.buat();
    data = toko.data;
    simpanan = SimpananKeranjang(data);
  });

  Future<int> banyak(String tabel) async =>
      (await data.customSelect('SELECT count(*) n FROM $tabel').getSingle())
          .read<int>('n');

  test(
    'muncul lagi dengan isi yang sama setelah aplikasi dibuka ulang',
    () async {
      final folder = await Directory.systemTemp.createTemp('kasirio_uji_');
      addTearDown(() => hapusFolder(folder));
      final file = File('${folder.path}/kasirio.db');

      final awal = dataUji(bukaFile(file));
      final tempat = await SimpananToko(awal).buat(nama: 'Toko Kenanga');
      final pesananId = await _pesanan(awal, tempat);
      final isi = _lengkap(
        tempat,
        pesananId: pesananId,
        pelangganId: await _pelanggan(awal, tempat),
        barangId: await _barang(awal, tempat),
      );
      await SimpananKeranjang(awal).simpan(isi);
      await awal.close();

      final lagi = dataUji(bukaFile(file));
      final hasil = (await SimpananKeranjang(lagi).ambil(tempat))!;
      expect(hasil.keranjang, isi.keranjang);
      expect(hasil.keranjang.pesananId, pesananId);
      expect(hasil.baris, isi.baris);
      expect(hasil.biaya, isi.biaya);
    },
  );

  test('tidak masuk pesanan tertahan', () async {
    await simpanan.simpan(IsiKeranjang(_kosong(toko.tempat)));

    expect(await banyak('keranjang'), 1);
    expect(await banyak('pesanan_tertahan'), 0);
    expect(await banyak('pesanan_baris'), 0);
  });

  test(
    'satu per perangkat, dan simpanan baru mengganti seluruh isinya',
    () async {
      final id = toko.tempat.perangkatId;
      await simpanan.simpan(
        IsiKeranjang(
          _kosong(toko.tempat),
          baris: [_baris(id, 0), _baris(id, 1)],
          biaya: [
            KeranjangBiaya(
              perangkatId: id,
              urutan: 0,
              nama: 'Bungkus',
              jumlah: 1000,
            ),
          ],
        ),
      );
      await simpanan.simpan(
        IsiKeranjang(_kosong(toko.tempat), baris: [_baris(id, 0)]),
      );

      expect(await banyak('keranjang'), 1);
      expect(await banyak('keranjang_baris'), 1);
      expect(await banyak('keranjang_biaya'), 0);
    },
  );

  test('simpanan yang ditolak tidak merusak keranjang sebelumnya', () async {
    final id = toko.tempat.perangkatId;
    final lama = IsiKeranjang(_kosong(toko.tempat), baris: [_baris(id, 0)]);
    await simpanan.simpan(lama);

    await expectLater(
      simpanan.simpan(
        IsiKeranjang(
          _kosong(toko.tempat),
          baris: [_baris(id, 0), _baris(id, 1, jumlah: 0)],
        ),
      ),
      ditolakTabel('CHECK constraint failed'),
    );
    expect((await simpanan.ambil(toko.tempat))!.baris, lama.baris);
  });

  test('dikosongkan bersama notanya, atau tidak sama sekali', () async {
    final id = toko.tempat.perangkatId;
    await simpanan.simpan(
      IsiKeranjang(_kosong(toko.tempat), baris: [_baris(id, 0)]),
    );

    await expectLater(
      data.transaction(() async {
        await simpanan.kosongkan(toko.tempat);
        throw StateError('nota gagal disimpan');
      }),
      throwsStateError,
    );
    expect((await simpanan.ambil(toko.tempat))!.baris, hasLength(1));

    await simpanan.kosongkan(toko.tempat);
    expect(await simpanan.ambil(toko.tempat), isNull);
    expect(await banyak('keranjang_baris'), 0);
  });
}

Keranjang _kosong(Tempat tempat) => Keranjang(
  perangkatId: tempat.perangkatId,
  jenis: JenisPesanan.umum,
  layananPersen: 0,
  pajakPersen: 0,
);

KeranjangBaris _baris(String perangkatId, int urutan, {int jumlah = 1000}) =>
    KeranjangBaris(
      perangkatId: perangkatId,
      urutan: urutan,
      nama: 'Barang uji',
      isi: 1,
      jumlah: jumlah,
      harga: 10000,
    );

/// Semua kolom terisi di salah satu barisnya.
IsiKeranjang _lengkap(
  Tempat tempat, {
  required String pesananId,
  required String pelangganId,
  required String barangId,
}) {
  final id = tempat.perangkatId;
  return IsiKeranjang(
    Keranjang(
      perangkatId: id,
      pesananId: pesananId,
      jenis: JenisPesanan.meja,
      nama: 'Pesanan uji',
      meja: '7',
      catatan: 'Tanpa sambal',
      pelangganId: pelangganId,
      namaDiskon: 'Diskon uji',
      diskonPersen: 1000,
      layananPersen: 500,
      namaPajak: 'PPN',
      pajakPersen: 1100,
    ),
    baris: [
      KeranjangBaris(
        perangkatId: id,
        urutan: 0,
        barangId: barangId,
        nama: 'Beras',
        satuan: 'kg',
        isi: 1,
        jumlah: 667,
        harga: 15000,
        nominal: 10000,
      ),
      KeranjangBaris(
        perangkatId: id,
        urutan: 1,
        barangId: barangId,
        nama: 'Beras',
        satuan: 'Karung',
        isi: 25,
        jumlah: 2000,
        harga: 350000,
        hargaAsal: 360000,
        diskonPersen: 500,
        catatan: 'Diantar',
      ),
      KeranjangBaris(
        perangkatId: id,
        urutan: 2,
        nama: 'Barang lain',
        isi: 1,
        jumlah: 1000,
        harga: 5000,
        diskonRupiah: 500,
      ),
    ],
    biaya: [
      KeranjangBiaya(perangkatId: id, urutan: 0, nama: 'Bungkus', jumlah: 1000),
      KeranjangBiaya(perangkatId: id, urutan: 1, nama: 'Antar', jumlah: 5000),
    ],
  );
}

Future<String> _pesanan(DataKasirio data, Tempat tempat) async {
  final id = idBaru();
  final waktu = data.sekarang();
  final staf = await data.select(data.tabelStaf).getSingle();
  await data
      .into(data.tabelPesananTertahan)
      .insert(
        TabelPesananTertahanCompanion.insert(
          id: id,
          usahaId: tempat.usahaId,
          tokoId: tempat.tokoId,
          perangkatId: tempat.perangkatId,
          stafId: staf.id,
          jenis: JenisPesanan.meja,
          dibuatPada: waktu,
          diubahPada: waktu,
        ),
      );
  return id;
}

Future<String> _pelanggan(DataKasirio data, Tempat tempat) async {
  final id = idBaru();
  final waktu = data.sekarang();
  await data
      .into(data.tabelPelanggan)
      .insert(
        TabelPelangganCompanion.insert(
          id: id,
          usahaId: tempat.usahaId,
          nama: 'Pelanggan uji',
          dibuatPada: waktu,
          diubahPada: waktu,
        ),
      );
  return id;
}

Future<String> _barang(DataKasirio data, Tempat tempat) async {
  final id = idBaru();
  final waktu = data.sekarang();
  await data
      .into(data.tabelBarang)
      .insert(
        TabelBarangCompanion.insert(
          id: id,
          usahaId: tempat.usahaId,
          nama: 'Beras',
          kode: 'B-1',
          satuan: 'kg',
          hargaJual: 15000,
          dibuatPada: waktu,
          diubahPada: waktu,
        ),
      );
  return id;
}
