import 'package:drift/drift.dart' show Value;
import 'package:flutter_test/flutter_test.dart';
import 'package:kasir/aplikasi/struk/penulis_struk.dart';
import 'package:kasir/aplikasi/struk/susunan_struk.dart';
import 'package:kasir/data/data_kasirio.dart';
import 'package:kasir/data/setelan_kasir.dart';
import 'package:kasir/data/setelan_struk.dart';
import 'package:kasir/data/simpanan/pembaca_nota.dart';
import 'package:kasir/data/simpanan/simpanan_pengaturan.dart';
import 'package:kasir/data/simpanan/simpanan_toko.dart';
import 'package:kasir/data/tabel/nota.dart';
import 'package:kasir/data/tabel/pembayaran.dart';

import '../data/alat_data.dart';
import '../data/alat_jualan.dart';
import '../data/alat_nota.dart';
import '../data/alat_retur.dart';

void main() {
  Future<List<String>> struk(
    TokoUji toko,
    NotaLengkap nota, {
    int lebar = 32,
    SetelanStruk setelan = const SetelanStruk(),
    bool ulang = false,
  }) async {
    final baris = susunStruk(
      nota,
      toko: await SimpananToko(toko.data).toko(toko.tempat),
      lebar: lebar,
      setelan: setelan,
      cetakUlang: ulang,
    );
    for (final b in baris) {
      expect(b.teks.length, lessThanOrEqualTo(lebar), reason: b.teks);
    }
    return [for (final b in baris) b.teks];
  }

  /// "Subtotal" dan nilainya, apa pun jaraknya.
  Matcher punya(String nama, String nilai) => contains(
    matches(RegExp('^${RegExp.escape(nama)} +${RegExp.escape(nilai)}\$')),
  );

  test('contoh lengkap 58 mm', () async {
    final toko = await TokoUji.buat();
    await (toko.data.update(toko.data.tabelToko)).write(
      const TabelTokoCompanion(
        alamat: Value('Jl. Contoh No. 1'),
        kota: Value('Kota Contoh'),
        telepon: Value('0812-0000-0000'),
      ),
    );
    final id = await toko.barang('Teh Botol');
    final nota = await toko.jualNota(
      toko.isiKeranjang([
        toko.baris(id, nama: 'Teh Botol', jumlah: 2000, harga: 5000),
      ]),
      bayar: [(JenisBayar.tunai, 20000)],
    );
    final waktu = nota.nota.waktu.toLocal();
    final jam =
        '${'${waktu.hour}'.padLeft(2, '0')}.'
        '${'${waktu.minute}'.padLeft(2, '0')}';
    final tanggal = '${waktu.day} Des 2026, $jam';
    expect(await struk(toko, nota), [
      '          Toko Kenanga',
      ' Jl. Contoh No. 1, Kota Contoh',
      '         0812-0000-0000',
      '--------------------------------',
      'Nota        ${nota.nota.nomor}',
      'Nomor urut                     1',
      'Tanggal${tanggal.padLeft(25)}',
      'Kasir${nota.kasir.padLeft(27)}',
      '--------------------------------',
      'Teh Botol',
      '2 x 5.000                 10.000',
      '--------------------------------',
      'TOTAL                  Rp 10.000',
      'Tunai                     20.000',
      'Kembalian                 10.000',
      '--------------------------------',
      '  Terima kasih atas kunjungan',
      '             Anda!',
    ]);
  });

  for (final lebar in [24, 32, 48]) {
    test('semua bagian total sama dengan notanya, $lebar huruf', () async {
      final toko = await TokoUji.buat();
      await SimpananPengaturan(toko.data)
          .simpan(toko.tempat, toko.pemilik, SetelanKasir.pembulatan, 500);
      final id = await toko.barang('Beras');
      final rina = await toko.pelanggan('Bu Rina');
      final isi = toko.isiKeranjang(
        [
          toko.baris(
            id,
            nama: 'Beras Pandan Wangi Super Pulen Kemasan 5 Kilogram',
            jumlah: 2000,
            harga: 78500,
            diskonPersen: 1000,
          ),
          toko.baris(null, nama: 'Telur', harga: 28000, nominal: 10000),
        ],
        pelangganId: rina,
        diskonRupiah: 1300,
        layanan: 500,
        pajak: 1100,
        biaya: [('Bungkus', 1000)],
        meja: '7',
        catatan: 'Jangan pakai plastik',
      );
      final nota = await toko.jualNota(
        isi,
        kelipatan: 500,
        bayar: [(JenisBayar.tunai, 50000)],
        kasbon: true,
        tempoHari: 7,
      );
      final n = nota.nota;
      String a(int angka) => tulis(angka);
      final teks = await struk(
        toko,
        nota,
        lebar: lebar,
        setelan: const SetelanStruk(
          nomorBarang: true,
          jumlahBarang: true,
          persenPajak: true,
          tandaTangan: true,
        ),
      );
      expect(teks, punya('Subtotal', a(n.subtotal)));
      expect(teks, punya('Diskon', a(-n.diskon)));
      expect(teks, punya('Layanan 5%', a(n.layanan)));
      expect(teks, punya('Pajak 11%', a(n.pajak)));
      expect(teks, punya('Bungkus', '1.000'));
      expect(teks, punya('Pembulatan', a(n.pembulatan)));
      expect(teks, punya('TOTAL', 'Rp ${a(n.total)}'));
      expect(teks, punya('Tunai', '50.000'));
      expect(teks, punya('Kasbon', a(nota.kasbon)));
      expect(teks, punya('Pelanggan', 'Bu Rina'));
      expect(teks, punya('Meja', '7'));
      expect(teks.join('\n'), contains('Jatuh tempo'));
      expect(teks.join(' '), contains('Jangan pakai plastik'));
      expect(teks.join(' '), contains('Tanda tangan'));
      // Baris menurut nominal tetap sebesar yang diketik.
      expect(teks.any((t) => t.endsWith(' 10.000')), isTrue);
      expect(
        teks.join(' ').replaceAll(RegExp(' +'), ' '),
        allOf(
          contains('1. Beras Pandan Wangi Super Pulen Kemasan 5 Kilogram'),
          contains('Diskon 10%, 7.850 per Pcs'),
          contains(a(nota.baris.first.baris.subtotal)),
        ),
      );
    });
  }

  test('bagi dua cara bayar, dan tanda tangan hanya untuk kasbon', () async {
    final toko = await TokoUji.buat();
    final nota = await toko.jualNota(
      toko.isiKeranjang([toko.baris(null, harga: 14000)]),
      bayar: [(JenisBayar.qris, 4000), (JenisBayar.tunai, 15000)],
    );
    final teks = await struk(
      toko,
      nota,
      setelan: const SetelanStruk(tandaTangan: true),
    );
    expect(teks, punya('QRIS', '4.000'));
    expect(teks, punya('Tunai', '15.000'));
    expect(teks, punya('Kembalian', '5.000'));
    expect(teks.join(), isNot(contains('Tanda tangan')));
    expect(teks.join(), isNot(contains('Subtotal')));
  });

  test('pilihan isi struk', () async {
    final toko = await TokoUji.buat();
    final id = await toko.barang('Telur');
    final nota = await toko.jualNota(
      toko.isiKeranjang([
        toko.baris(id, nama: 'Telur', jumlah: 500, harga: 28000),
        toko.baris(id, nama: 'Gula', jumlah: 2000, harga: 1000),
      ]),
    );
    var teks = await struk(toko, nota);
    // Jumlah pecahan selalu bersatuan.
    expect(teks, punya('0,5 Pcs x 28.000', '14.000'));
    expect(teks, punya('2 x 1.000', '2.000'));
    expect(teks.join(), isNot(contains('CETAK ULANG')));

    teks = await struk(
      toko,
      nota,
      ulang: true,
      setelan: const SetelanStruk(
        atas: 'Buka tiap hari',
        bawah: '',
        kasir: false,
        satuan: true,
      ),
    );
    expect(teks, punya('2 Pcs x 1.000', '2.000'));
    expect(teks.where((t) => t.trim() == 'CETAK ULANG'), hasLength(1));
    expect(teks.join(), contains('Buka tiap hari'));
    expect(teks.join('\n'), isNot(contains('Kasir')));
    expect(teks.last, '-' * 32);
  });

  test('nota batal dan retur diberi judul, angkanya tetap minus', () async {
    final toko = await TokoUji.buat();
    for (final (jenis, judul) in [
      (JenisNota.retur, 'RETUR BARANG'),
      (JenisNota.batal, 'NOTA DIBATALKAN'),
    ]) {
      final asal = await toko.nota(baris: [const BarisUji()]);
      final id = await toko.nota(
        jenis: jenis,
        asal: asal,
        baris: [const BarisUji(jumlah: -1000, subtotal: -10000)],
      );
      final nota = await PembacaNota(toko.data).ambil(toko.tempat, id);
      final teks = await struk(toko, nota!);
      expect(teks.join(), contains(judul));
      expect(teks, punya('TOTAL', '-Rp 10.000'));
    }
  });

  test('struk retur menyebut nota asal, alasan, dan uang kembali', () async {
    final toko = await TokoUji.buat();
    final siti = await toko.pelanggan('Bu Siti');
    final asal = await toko.jualNota(
      toko.isiKeranjang([
        toko.baris(null, jumlah: 3000, harga: 5000),
      ], pelangganId: siti),
      bayar: [(JenisBayar.tunai, 12000)],
      kasbon: true,
    );
    final retur = await toko.retur(asal, [1000]);
    final teks = await struk(toko, retur);
    expect(teks, punya('Nota asal', asal.nota.nomor));
    expect(teks.join('\n'), contains('Alasan'));
    expect(teks, punya('TOTAL', '-Rp 5.000'));
    expect(teks, punya('Kasbon berkurang', '3.000'));
    expect(teks, punya('Kembali Tunai', '2.000'));
    // Tanda tangan hanya untuk yang berhutang.
    expect(teks.join('\n'), isNot(contains('Tanda tangan')));
  });

  test('nama dan nilai yang tidak muat turun, tidak dipotong', () {
    final p = PenulisStruk(10)
      ..dua('Total', '1.000.000')
      ..dua('A', '12345678')
      ..dua('Panjangsekali', '5')
      ..tengah('é × 1🙂');
    expect(
      [for (final b in p.baris) b.teks],
      [
        'Total',
        ' 1.000.000',
        'A 12345678',
        'Panjangsek',
        'ali',
        '         5',
        '  e x 1?',
      ],
    );
  });
}

/// Ditulis sendiri, supaya tidak memakai penulis angka milik struknya.
String tulis(int angka) {
  final teks = '${angka.abs()}'.replaceAllMapped(
    RegExp(r'\B(?=(\d{3})+$)'),
    (_) => '.',
  );
  return angka < 0 ? '-$teks' : teks;
}
