import '../../data/data_kasirio.dart';
import '../../data/setelan_struk.dart';
import '../../data/simpanan/pembaca_nota.dart';
import '../../data/tabel/nota.dart';
import '../../data/tabel/pembayaran.dart';
import '../../perangkat/esc_pos.dart';
import '../../tampilan/penyaring_angka.dart';
import '../../tampilan/waktu.dart';

import 'package:inti_dart/inti_dart.dart';

import 'penulis_struk.dart';

/// Huruf per baris kalau belum ada printer: kertas 58 mm.
const lebarStrukBawaan = 32;

/// Struk pembeli, sama persis di layar dan di printer.
///
/// Semua angkanya disalin dari nota, tidak dihitung ulang.
List<BarisCetak> susunStruk(
  NotaLengkap n, {
  required Toko toko,
  required int lebar,
  SetelanStruk setelan = const SetelanStruk(),
  bool cetakUlang = false,
}) {
  final nota = n.nota;
  final p = PenulisStruk(lebar)..tengah(toko.nama, tebal: true);
  if (toko.motto case final motto?) p.tengah(motto);
  if (setelan.alamat) {
    p.tengah([?toko.alamat, ?toko.kota].join(', '));
    if (toko.telepon case final telepon?) p.tengah(telepon);
  }
  p.tengah(setelan.atas);
  if (cetakUlang) p.tengah('CETAK ULANG', tebal: true);
  switch (nota.jenis) {
    case JenisNota.batal:
      p.tengah('NOTA DIBATALKAN', tebal: true);
    case JenisNota.retur:
      p.tengah('RETUR BARANG', tebal: true);
    case JenisNota.jual || JenisNota.terlewat:
      break;
  }

  p
    ..garis()
    ..dua('Nota', nota.nomor)
    ..dua('Nomor urut', '${nota.nomorUrut}')
    ..dua('Tanggal', tulisWaktu(nota.waktu));
  final kembali =
      nota.jenis == JenisNota.batal || nota.jenis == JenisNota.retur;
  if (n.nomorAsal case final asal?) {
    p.dua(kembali ? 'Nota asal' : 'Tukar dari', asal);
  }
  if (nota.alasan case final alasan?) {
    p.dua('Alasan', nota.keteranganAlasan ?? alasan.nama);
  }
  if (setelan.kasir) p.dua('Kasir', n.kasir);
  if (nota.namaPelanggan case final nama?) p.dua('Pelanggan', nama);
  if (setelan.alamatPelanggan) {
    if (n.pelanggan?.alamat case final alamat?) p.dua('Alamat', alamat);
  }
  if (nota.meja case final meja?) p.dua('Meja', meja);
  p.garis();

  for (final (i, BarisNota(baris: b)) in n.baris.indexed) {
    final satuan = b.satuan;
    // Jumlah pecahan tanpa satuan membingungkan: 0,5 apa?
    final pakaiSatuan =
        satuan != null && (setelan.satuan || b.jumlah % 1000 != 0);
    p
      ..kiri('${setelan.nomorBarang ? '${i + 1}. ' : ''}${b.nama}')
      ..dua(
        '${tulisJumlah(b.jumlah)}${pakaiSatuan ? ' $satuan' : ''}'
        ' x ${tulisAngka(b.harga)}',
        tulisAngka(b.subtotal),
      );
    if (b.diskon > 0) {
      final persen = b.diskonPersen;
      p.kiri(
        'Diskon ${persen == null ? '' : '${tulisPersen(persen)}, '}'
        '${tulisAngka(b.diskon)} per ${satuan ?? 'barang'}',
      );
    }
    if (b.catatan case final catatan?) p.kiri('* $catatan');
  }
  p.garis();

  String persen(int nilai) => nilai == 0 ? '' : ' ${tulisPersen(nilai)}';
  if (nota.total != nota.subtotal || n.biaya.isNotEmpty) {
    p.dua('Subtotal', tulisAngka(nota.subtotal));
  }
  if (nota.diskon != 0) {
    p.dua(
      '${nota.namaDiskon ?? 'Diskon'}${persen(nota.diskonPersen ?? 0)}',
      tulisAngka(-nota.diskon),
    );
  }
  if (nota.layanan != 0) {
    p.dua('Layanan${persen(nota.layananPersen)}', tulisAngka(nota.layanan));
  }
  if (nota.pajak != 0) {
    p.dua(
      '${nota.namaPajak ?? 'Pajak'}'
      '${setelan.persenPajak ? persen(nota.pajakPersen) : ''}',
      tulisAngka(nota.pajak),
    );
  }
  for (final b in n.biaya) {
    p.dua(b.nama, tulisAngka(b.jumlah));
  }
  if (nota.pembulatan != 0) {
    p.dua('Pembulatan', tulisAngka(nota.pembulatan));
  }
  if (setelan.jumlahBarang) {
    p.dua(
      'Jumlah barang',
      tulisJumlah(n.baris.fold(0, (a, b) => a + b.baris.jumlah)),
    );
  }
  p.dua('TOTAL', tulisRupiah(nota.total), tebal: true);
  for (final b in n.bayar) {
    // Ditulis positif, karena namanya sudah menyebut arah uangnya.
    if (!kembali) {
      p.dua(b.nama, tulisAngka(b.diterima ?? b.jumlah));
    } else if (b.jenis == JenisBayar.kasbon) {
      p.dua('Kasbon berkurang', tulisAngka(-b.jumlah));
    } else {
      p.dua('Kembali ${b.nama}', tulisAngka(-b.jumlah));
    }
  }
  if (n.kembalian != 0) p.dua('Kembalian', tulisAngka(n.kembalian));
  if (n.jatuhTempo case final tempo?) p.dua('Jatuh tempo', tulisTanggal(tempo));
  if (nota.keterangan case final keterangan?) {
    p
      ..garis()
      ..kiri(keterangan);
  }
  p.garis();
  if (setelan.tandaTangan && n.kasbon > 0) {
    p
      ..tengah('Tanda tangan')
      ..kosong(3)
      ..tengah('(${'.' * 20})');
  }
  p.tengah(setelan.bawah);
  return p.baris;
}
