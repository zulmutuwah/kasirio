import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:flutter_test/flutter_test.dart';
import 'package:kasir/data/data_kasirio.dart';
import 'package:kasir/data/simpanan/simpanan_pengaturan.dart';
import 'package:kasir/data/tabel/pengaturan.dart';
import 'package:kasir/data/tabel/usaha.dart';

import '../alat_data.dart';

final _suara = Setelan.nyala('suara', Lingkup.perangkat, bawaan: true);
final _lembar = Setelan.angka('lembar', Lingkup.toko, bawaan: 1);
final _jenis = Setelan.pilihan(
  'jenis',
  Lingkup.usaha,
  JenisUsaha.values,
  bawaan: JenisUsaha.lainnya,
);

void main() {
  late TokoUji uji;
  late SimpananPengaturan simpanan;

  setUp(() async {
    uji = await TokoUji.buat();
    simpanan = SimpananPengaturan(uji.data);
  });

  Future<void> simpan<T>(Setelan<T> setelan, T nilai) =>
      simpanan.simpan(uji.tempat, uji.pemilik, setelan, nilai);

  test('memakai nilai bawaan sebelum diisi', () async {
    expect(await simpanan.ambil(uji.tempat, _suara), isTrue);
    expect(await simpanan.ambil(uji.tempat, _lembar), 1);
    expect(await simpanan.ambil(uji.tempat, _jenis), JenisUsaha.lainnya);
  });

  test('disimpan sesuai lingkupnya', () async {
    await simpan(_suara, false);
    await simpan(_lembar, 2);
    await simpan(_jenis, JenisUsaha.jasa);

    expect(await simpanan.ambil(uji.tempat, _suara), isFalse);
    expect(await simpanan.ambil(uji.tempat, _lembar), 2);
    expect(await simpanan.ambil(uji.tempat, _jenis), JenisUsaha.jasa);

    final baris = await uji.data.select(uji.data.tabelPengaturan).get();
    expect(
      {for (final b in baris) b.kunci: b.pemilikId},
      {
        'suara': uji.tempat.perangkatId,
        'lembar': uji.tempat.tokoId,
        'jenis': uji.tempat.usahaId,
      },
    );
  });

  test(
    'mengganti nilai tidak menambah baris, dan setiap ganti dicatat',
    () async {
      await simpan(_lembar, 1);
      await simpan(_lembar, 2);
      await simpan(_lembar, 2);
      await simpan(_lembar, 1);
      expect(
        await uji.data.select(uji.data.tabelPengaturan).get(),
        hasLength(1),
      );
      expect(await uji.tindakan(), [
        'toko_dibuat',
        'pengaturan_diubah',
        'pengaturan_diubah',
      ]);
    },
  );

  test('nilai yang tidak dikenal kembali ke bawaan', () async {
    await simpan(_lembar, 3);
    await uji.data
        .update(uji.data.tabelPengaturan)
        .write(const TabelPengaturanCompanion(nilai: Value('tiga')));
    expect(await simpanan.ambil(uji.tempat, _lembar), 1);
  });

  test('perubahan langsung diterima layar', () async {
    final diterima = expectLater(
      simpanan.pantau(uji.tempat, _suara),
      emitsInOrder([true, false]),
    );
    await pumpEventQueue();
    await simpan(_suara, false);
    await diterima;
  });
}
