import 'package:flutter_test/flutter_test.dart';
import 'package:kasir/data/simpanan/simpanan_shift.dart';
import 'package:kasir/data/tabel/pembayaran.dart';
import 'package:kasir/fitur/shift/rekap_shift.dart';

import '../../data/alat_data.dart';
import '../../data/alat_nota.dart';

void main() {
  Future<RekapShift> rekap({String catatan = '', String ket = 'Galon'}) async {
    // Jam setempat, supaya tulisannya sama di semua komputer.
    var jam = DateTime(2026, 12, 26, 8);
    final toko = await TokoUji.buat(
      () => jam = jam.add(const Duration(seconds: 1)),
    );
    final simpanan = SimpananShift(toko.data);
    final laci = (await simpanan.pantauLaci(toko.tempat).first).single.laci;
    final s = await simpanan.buka(
      toko.tempat,
      toko.pemilik,
      laciId: laci.id,
      uangAwal: 100000,
    );
    await toko.jualNota(toko.isiKeranjang([toko.baris(null, harga: 15000)]));
    await toko.jualNota(
      toko.isiKeranjang([toko.baris(null, harga: 20000)]),
      bayar: [(JenisBayar.qris, 20000)],
    );
    await simpanan.catatKas(
      toko.tempat,
      toko.pemilik,
      s.id,
      masuk: false,
      jumlah: 21000,
      keterangan: ket,
    );
    jam = DateTime(2026, 12, 26, 17);
    await simpanan.tutup(
      toko.tempat,
      toko.pemilik,
      s.id,
      terhitung: 93500,
      ditinggal: 50000,
      catatan: catatan,
    );
    return RekapShift(
      (await simpanan.ambil(toko.tempat, toko.pemilik.stafId, s.id))!,
      toko: 'Toko Kenanga',
    );
  }

  test('susunan untuk kertas 58 mm', () async {
    expect((await rekap()).baris(32), [
      '          Toko Kenanga',
      '          REKAP SHIFT',
      '-' * 32,
      'Kasir                Kasir Utama',
      'Laci                  Laci utama',
      'Mulai         26 Des 2026, 08.00',
      'Selesai       26 Des 2026, 17.00',
      'Nota                           2',
      '-' * 32,
      'Uang awal             Rp 100.000',
      'Penjualan tunai        Rp 15.000',
      'Kas masuk                   Rp 0',
      'Kas keluar            -Rp 21.000',
      '-' * 32,
      'Seharusnya             Rp 94.000',
      'Uang di laci           Rp 93.500',
      'Selisih            Kurang Rp 500',
      'Ditinggal              Rp 50.000',
      'Diambil                Rp 43.500',
      '-' * 32,
      'Tidak masuk laci',
      'QRIS                   Rp 20.000',
      '-' * 32,
      'Kas masuk dan keluar',
      'Galon                 -Rp 21.000',
      '-' * 32,
    ]);
  });

  test('tulisan panjang dan huruf khusus tetap muat', () async {
    final r = await rekap(
      catatan: 'Kembalian “salah” – ${'x' * 60} 🙂',
      ket: 'Beli galon, sabun cuci piring, dan plastik untuk minggu depan',
    );
    for (final lebar in [32, 48]) {
      final baris = r.baris(lebar);
      for (final b in baris) {
        expect(b.length, lessThanOrEqualTo(lebar), reason: b);
        expect(b, matches(RegExp(r'^[\x20-\x7e]*$')));
      }
      expect(baris.join(' '), contains('-Rp 21.000'));
    }
    expect(r.pesan, contains('26 Des 2026, 08.00 sampai 17.00'));
    expect(r.pesan, contains('Selisih: Kurang Rp 500'));
  });
}
