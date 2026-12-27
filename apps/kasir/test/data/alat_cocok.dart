import 'package:kasir/data/data_kasirio.dart';

/// Yang harus selalu benar di seluruh data toko, apa pun urutan kejadiannya.
///
/// Setiap permintaan mencari baris yang tidak cocok, dihitung langsung dari
/// tabelnya, tanpa memakai hitungan aplikasi.
const _aturan = {
  'stok berbeda dari riwayatnya':
      'SELECT s.barang_id AS id FROM stok s WHERE s.jumlah <> ('
      'SELECT coalesce(sum(r.jumlah), 0) FROM stok_riwayat r '
      'WHERE r.barang_id = s.barang_id AND r.toko_id = s.toko_id)',
  'stok berbeda dari sisa lapisannya':
      'SELECT s.barang_id AS id FROM stok s WHERE max(s.jumlah, 0) <> ('
      'SELECT coalesce(sum(l.sisa), 0) FROM stok_lapisan l '
      'WHERE l.barang_id = s.barang_id AND l.toko_id = s.toko_id)',
  'lapisan di luar batas':
      'SELECT id FROM stok_lapisan WHERE sisa < 0 OR sisa > jumlah_awal '
      'OR nilai_sisa < 0 OR (sisa = 0 AND nilai_sisa <> 0)',
  'riwayat stok berbeda dari barang di notanya':
      'SELECT b.id FROM nota_baris b WHERE b.stok_dihitung = 1 '
      'AND b.jumlah * b.isi <> -(SELECT coalesce(sum(r.jumlah), 0) '
      'FROM stok_riwayat r WHERE r.nota_baris_id = b.id)',
  'total nota berbeda dari rinciannya':
      'SELECT id FROM nota WHERE total <> '
      'subtotal - diskon + layanan + pajak + biaya_lain + pembulatan',
  'total nota berbeda dari pembayarannya':
      'SELECT n.id FROM nota n WHERE n.total <> ('
      'SELECT coalesce(sum(y.jumlah), 0) FROM nota_bayar y '
      'WHERE y.nota_id = n.id)',
  'subtotal nota berbeda dari barisnya':
      'SELECT n.id FROM nota n WHERE n.subtotal <> ('
      'SELECT coalesce(sum(b.subtotal), 0) FROM nota_baris b '
      'WHERE b.nota_id = n.id)',
  'modal baris berbeda dari lapisan yang dipakainya':
      'SELECT b.id FROM nota_baris b WHERE b.modal IS NOT NULL '
      'AND b.stok_dihitung = 1 AND b.modal <> ('
      'SELECT coalesce(sum(m.nilai), 0) FROM nota_modal m '
      'WHERE m.nota_baris_id = b.id)',
  'nomor nota kembar':
      'SELECT max(id) AS id FROM nota GROUP BY toko_id, nomor '
      'HAVING count(*) > 1',
  // Nota batal, atau retur yang menghabiskan barangnya, menyisakan nol.
  'jumlah pembatalan berbeda dari notanya':
      'SELECT n.id FROM nota n INNER JOIN nota k ON k.nota_asal_id = n.id '
      "WHERE k.jenis = 'batal' AND (n.total + k.total <> 0 "
      'OR n.subtotal + k.subtotal <> 0 OR n.diskon + k.diskon <> 0 '
      'OR n.layanan + k.layanan <> 0 OR n.pajak + k.pajak <> 0 '
      'OR n.biaya_lain + k.biaya_lain <> 0 '
      'OR n.pembulatan + k.pembulatan <> 0 '
      'OR n.untung + k.untung <> 0 OR n.mdr + k.mdr <> 0)',
  'jumlah semua retur berbeda dari notanya':
      'WITH r AS (SELECT nota_asal_id AS id, sum(total) AS total, '
      'sum(subtotal) AS subtotal, sum(diskon) AS diskon, '
      'sum(layanan) AS layanan, sum(pajak) AS pajak, '
      'sum(pembulatan) AS pembulatan, sum(biaya_lain) AS biaya_lain, '
      "sum(untung) AS untung FROM nota WHERE jenis = 'retur' "
      'GROUP BY nota_asal_id), '
      'kembali AS (SELECT n.nota_asal_id AS id, sum(b.jumlah * b.isi) AS j '
      'FROM nota n INNER JOIN nota_baris b ON b.nota_id = n.id '
      "WHERE n.jenis = 'retur' GROUP BY n.nota_asal_id), "
      'terjual AS (SELECT nota_id AS id, sum(jumlah * isi) AS j '
      'FROM nota_baris GROUP BY nota_id) '
      'SELECT n.id FROM nota n INNER JOIN r ON r.id = n.id '
      'INNER JOIN kembali k ON k.id = n.id '
      'INNER JOIN terjual t ON t.id = n.id '
      'WHERE r.biaya_lain <> 0 OR k.j + t.j < 0 OR (k.j + t.j = 0 AND ('
      'n.total - n.biaya_lain + r.total <> 0 '
      'OR n.subtotal + r.subtotal <> 0 OR n.diskon + r.diskon <> 0 '
      'OR n.layanan + r.layanan <> 0 OR n.pajak + r.pajak <> 0 '
      'OR n.pembulatan + r.pembulatan <> 0 '
      'OR n.untung + r.untung <> 0))',
  'laci berbeda dari jumlah catatannya':
      'SELECT k.id FROM shift_kas k WHERE k.saldo <> ('
      'SELECT sum(j.jumlah) FROM shift_kas j '
      'WHERE j.shift_id = k.shift_id AND j.rowid <= k.rowid)',
  'uang tunai nota berbeda dari catatan lacinya':
      'SELECT n.id FROM nota n WHERE n.shift_id IS NOT NULL AND ('
      'SELECT coalesce(sum(y.jumlah), 0) FROM nota_bayar y '
      "WHERE y.nota_id = n.id AND y.jenis = 'tunai') <> ("
      'SELECT coalesce(sum(k.jumlah), 0) FROM shift_kas k '
      'WHERE k.nota_id = n.id AND k.shift_id = n.shift_id)',
  'uang laci dari nota tanpa shift':
      'SELECT k.id FROM shift_kas k INNER JOIN nota n ON n.id = k.nota_id '
      'WHERE n.shift_id IS NOT k.shift_id',
  'shift yang ditutup berbeda dari catatannya':
      'SELECT h.id FROM shift h WHERE h.ditutup_pada IS NOT NULL '
      'AND h.seharusnya <> (SELECT sum(k.jumlah) FROM shift_kas k '
      'WHERE k.shift_id = h.id)',
  'kasbon berbeda dari pembayaran notanya':
      'SELECT n.id FROM nota n WHERE ('
      'SELECT coalesce(sum(y.jumlah), 0) FROM nota_bayar y '
      'INNER JOIN nota m ON m.id = y.nota_id '
      "WHERE y.jenis = 'kasbon' AND (m.id = n.id "
      "OR (m.nota_asal_id = n.id AND m.jenis IN ('batal', 'retur')))) <> ("
      'SELECT coalesce(sum(k.jumlah), 0) FROM kasbon_catatan k '
      "WHERE k.nota_id = n.id) AND n.jenis = 'jual'",
  'kasbon minus':
      'SELECT nota_id AS id FROM kasbon_catatan GROUP BY nota_id '
      'HAVING sum(jumlah) < 0',
};

/// Kosong kalau semuanya cocok.
Future<List<String>> yangTidakCocok(DataKasirio data) async => [
  for (final MapEntry(key: nama, value: sql) in _aturan.entries)
    for (final b in await data.customSelect(sql).get())
      '$nama: ${b.data['id']}',
  for (final b in await data.customSelect('PRAGMA foreign_key_check').get())
    'tautan putus: ${b.data}',
];
