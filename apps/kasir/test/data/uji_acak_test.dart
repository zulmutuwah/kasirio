import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:inti_dart/inti_dart.dart' hide Diskon;
import 'package:kasir/data/data_kasirio.dart';
import 'package:kasir/data/hitungan_keranjang.dart';
import 'package:kasir/data/metode_modal.dart';
import 'package:kasir/data/setelan_kasir.dart';
import 'package:kasir/data/simpanan/pembaca_laporan.dart';
import 'package:kasir/data/simpanan/pembaca_nota.dart';
import 'package:kasir/data/simpanan/simpanan_cara_bayar.dart';
import 'package:kasir/data/simpanan/simpanan_pengaturan.dart';
import 'package:kasir/data/simpanan/simpanan_pin.dart';
import 'package:kasir/data/simpanan/simpanan_shift.dart';
import 'package:kasir/data/simpanan/umum.dart';
import 'package:kasir/data/tabel/nota.dart';
import 'package:kasir/data/tabel/pembayaran.dart';
import 'package:kasir/data/tabel/staf.dart';
import 'package:kasir/data/tabel/stok.dart';

import 'alat_barang.dart';
import 'alat_cocok.dart';
import 'alat_data.dart';
import 'alat_jualan.dart';
import 'alat_nota.dart';
import 'alat_retur.dart';

/// Toko yang kejadiannya diacak, dengan buku catatan sendiri.
///
/// Bukunya hanya menjumlahkan yang diminta, tanpa membaca database, supaya
/// kesalahan yang sama tidak terjadi di dua tempat.
class _TokoAcak {
  _TokoAcak(this.toko, this.acak, this.kasir, this.bukti);

  final TokoUji toko;
  final Random acak;
  final Pelaku kasir;
  final BuktiPemilik bukti;

  final barang = <String>[];
  final pelanggan = <String>[];

  /// Buku catatan.
  final stok = <String, int>{};
  final kasbon = <String, int>{};
  final kejadian = <String, int>{};
  final dijual = <NotaLengkap>[];
  int omzet = 0;
  int laci = 0;
  Shift? shift;

  SimpananShift get simpananShift => SimpananShift(toko.data);

  int antara(int a, int b) => a + acak.nextInt(b - a + 1);
  bool peluang(int persen) => acak.nextInt(100) < persen;
  T salahSatu<T>(List<T> isi) => isi[acak.nextInt(isi.length)];

  void hitung(String nama) =>
      kejadian.update(nama, (n) => n + 1, ifAbsent: () => 1);

  int tunai(NotaLengkap n) => n.bayar
      .where((b) => b.jenis == JenisBayar.tunai)
      .fold(0, (a, b) => a + b.jumlah);

  void catatNota(NotaLengkap n) {
    omzet += n.nota.total;
    if (shift != null) laci += tunai(n);
    for (final b in n.baris) {
      final id = b.baris.barangId;
      if (id != null && stok.containsKey(id)) {
        stok[id] = stok[id]! - b.baris.jumlah;
      }
    }
    if (n.nota.pelangganId case final p?) {
      kasbon[p] =
          (kasbon[p] ?? 0) +
          n.bayar
              .where((b) => b.jenis == JenisBayar.kasbon)
              .fold(0, (a, b) => a + b.jumlah);
    }
  }

  Future<void> jual({bool mati = false}) async {
    final olehKasir = peluang(40);
    final isi = toko.isiKeranjang(
      [
        for (var i = antara(1, 4); i > 0; i--)
          () {
            final id = peluang(10) ? null : salahSatu(barang);
            final harga = antara(2, 400) * 50 + (peluang(20) ? 7 : 0);
            // Beli senilai uang tertentu, misalnya beras Rp 10.000.
            if (id != null && peluang(10)) {
              final uang = antara(1, 40) * 500;
              return toko.baris(
                id,
                harga: harga,
                nominal: uang,
                jumlah: max(1, uang * 1000 ~/ harga),
              );
            }
            return toko.baris(
              id,
              harga: harga,
              jumlah: peluang(70) ? antara(1, 6) * 1000 : antara(1, 5000),
              diskonPersen: peluang(20) ? antara(1, 30) * 100 : null,
              diskonRupiah: peluang(10) ? antara(1, 100) : null,
            );
          }(),
      ],
      pelangganId: peluang(40) ? salahSatu(pelanggan) : null,
      diskonPersen: peluang(20) ? antara(1, 2500) : null,
      layanan: peluang(20) ? 500 : 0,
      pajak: peluang(40) ? 1100 : 0,
      biaya: [if (peluang(20)) ('Bungkus', antara(1, 10) * 250)],
    );
    final total = isi.total(kelipatan: 100).total;
    var bayar = [(JenisBayar.tunai, total + antara(0, 3) * 5000)];
    var pakaiKasbon = false;
    switch (acak.nextInt(5)) {
      case 0:
        bayar = [(JenisBayar.qris, total)];
      case 1 when total > 1:
        final qris = antara(1, total - 1);
        bayar = [(JenisBayar.qris, qris), (JenisBayar.tunai, total - qris)];
      case 2 when total > 0 && isi.keranjang.pelangganId != null:
        pakaiKasbon = true;
        final muka = peluang(50) ? 0 : antara(0, total - 1);
        bayar = [if (muka > 0) (JenisBayar.tunai, muka)];
    }
    if (total == 0) bayar = [];
    final pelaku = olehKasir
        ? Pelaku(kasir.stafId, disetujuiOleh: bukti.stafId)
        : toko.pemilik;

    if (mati) {
      final sebelum = await toko.potretData();
      await expectLater(
        toko.jualNota(
          isi,
          pelaku: pelaku,
          bayar: bayar,
          kasbon: pakaiKasbon,
          kelipatan: 100,
          sekalian: (_) => throw StateError('mati di tengah'),
        ),
        throwsStateError,
      );
      expect(await toko.potretData(), sebelum);
      return hitung('mati di tengah');
    }
    final n = await toko.jualNota(
      isi,
      pelaku: pelaku,
      bayar: bayar,
      kasbon: pakaiKasbon,
      tempoHari: pakaiKasbon && peluang(50) ? antara(1, 30) : null,
      kelipatan: 100,
    );
    expect(n.nota.total, total);
    catatNota(n);
    dijual.add(n);
    hitung(pakaiKasbon ? 'kasbon' : 'jual');
  }

  Future<void> kembalikan() async {
    if (dijual.isEmpty) return;
    // Yang baru lebih sering kembali.
    final n = peluang(50)
        ? dijual[max(0, dijual.length - antara(1, 8))]
        : salahSatu(dijual);
    final keadaan = await toko.keadaan(n);
    final lewat = switch (acak.nextInt(4)) {
      0 => JenisBayar.tunai,
      1 => JenisBayar.qris,
      _ => null,
    };
    if (keadaan.bisaDibatalkan && peluang(30)) {
      catatNota(
        await toko.simpanRetur(await toko.mintaRetur(n, null, lewat: lewat)),
      );
      return hitung('batal');
    }
    if (!keadaan.bisaDiretur) return;
    var kembali = [
      for (final s in keadaan.sisa)
        peluang(40)
            ? s
            : peluang(50)
            ? 0
            : antara(0, s),
    ];
    if (kembali.every((k) => k == 0)) kembali = keadaan.sisa;
    catatNota(await toko.retur(n, kembali, lewat: lewat));
    hitung('retur');
  }

  Future<void> ubahStok() async {
    final id = salahSatu(barang);
    final ada = stok[id];
    if (ada == null) return;
    switch (acak.nextInt(4)) {
      case 0 || 1:
        final jumlah = antara(1, 30) * 1000 + antara(0, 999);
        await toko.datang(id, jumlah, antara(10, 9000));
        stok[id] = ada + jumlah;
        hitung('barang datang');
      case 2:
        if (ada <= 0) return;
        final jumlah = antara(1, ada);
        await toko.stokToko.kurangi(
          toko.tempat,
          toko.pemilik,
          id,
          jumlah: Jumlah(jumlah),
          alasan: salahSatu([AlasanStok.rusak, AlasanStok.hilang]),
        );
        stok[id] = ada - jumlah;
        hitung('stok berkurang');
      case 3:
        final baru = antara(0, 20000);
        if (baru == ada) return;
        await toko.stokToko.samakan(
          toko.tempat,
          toko.pemilik,
          id,
          hitungan: Jumlah(baru),
          tercatat: ada,
        );
        stok[id] = baru;
        hitung('stok disamakan');
    }
  }

  Future<void> perbaikiHarga() async {
    final sisa = await toko.data
        .customSelect(
          'SELECT id FROM stok_lapisan WHERE sisa > 0 ORDER BY masuk_pada, id',
        )
        .get();
    if (sisa.isEmpty) return;
    await toko.stokToko.perbaikiHarga(
      toko.tempat,
      toko.pemilik,
      bukti,
      salahSatu(sisa).read<String>('id'),
      hargaBeli: antara(10, 9000),
    );
    hitung('harga beli dibetulkan');
  }

  Future<void> urusShift() async {
    final kini = shift;
    if (kini == null) {
      final awal = antara(0, 10) * 50000;
      final laciId =
          (await simpananShift.pantauLaci(toko.tempat).first).first.laci.id;
      shift = await simpananShift.buka(
        toko.tempat,
        toko.pemilik,
        laciId: laciId,
        uangAwal: awal,
      );
      laci = awal;
      return hitung('buka shift');
    }
    if (peluang(60)) {
      final masuk = laci <= 0 || peluang(50);
      final jumlah = masuk ? antara(1, 90000) : antara(1, laci);
      await simpananShift.catatKas(
        toko.tempat,
        toko.pemilik,
        kini.id,
        masuk: masuk,
        jumlah: jumlah,
        keterangan: 'Catatan uji',
      );
      laci += masuk ? jumlah : -jumlah;
      return hitung('kas');
    }
    final tutup = await simpananShift.tutup(
      toko.tempat,
      toko.pemilik,
      kini.id,
      terhitung: max(0, laci + antara(-5000, 5000)),
      dilihat: laci,
    );
    expect(tutup.seharusnya, laci);
    shift = null;
    laci = 0;
    hitung('tutup shift');
  }

  /// Database dibandingkan dengan dirinya sendiri dan dengan buku catatan.
  Future<void> cocokkan(String saat) async {
    final data = toko.data;
    expect(await yangTidakCocok(data), isEmpty, reason: saat);
    expect(
      {
        for (final s in await data.select(data.tabelStok).get())
          if (stok.containsKey(s.barangId)) s.barangId: s.jumlah,
      },
      stok,
      reason: saat,
    );
    if (shift case final s?) {
      expect(
        (await simpananShift.ambil(
          toko.tempat,
          toko.pemilik.stafId,
          s.id,
        ))!.hitungan!.isi,
        laci,
        reason: saat,
      );
    }
    final k = await data
        .customSelect(
          'SELECT pelanggan_id, sum(jumlah) AS j FROM kasbon_catatan '
          'GROUP BY 1 HAVING j <> 0',
        )
        .get();
    expect(
      {for (final b in k) b.read<String>('pelanggan_id'): b.read<int>('j')},
      {
        for (final MapEntry(:key, :value) in kasbon.entries)
          if (value != 0) key: value,
      },
      reason: saat,
    );
  }

  /// Laporan dibandingkan dengan semua nota yang dijumlahkan satu per satu.
  Future<void> cocokkanLaporan() async {
    final data = toko.data;
    final nota = await data.select(data.tabelNota).get();
    int jumlah(Iterable<Nota> n, int Function(Nota n) kolom) =>
        n.fold(0, (a, x) => a + kolom(x));
    final baris = await data.select(data.tabelNotaBaris).get();

    Future<LaporanPenjualan> baca({String? stafId, String? cara}) =>
        PembacaLaporan(data).pantauPenjualan(toko.tempat, toko.pemilik.stafId, (
          masa: null,
          stafId: stafId,
          cara: cara,
          pecah: PecahanMasa.hari,
          barang: 1000,
          banding: false,
        )).first;

    final semua = await baca();
    final a = semua.angka.laba!;
    expect(a.omzet, omzet);
    expect(a.omzet, jumlah(nota, (n) => n.total));
    expect(a.pajak, jumlah(nota, (n) => n.pajak));
    expect(a.biayaLain, jumlah(nota, (n) => n.biayaLain));
    expect(a.mdr, jumlah(nota, (n) => n.mdr));
    expect(a.untung, jumlah(nota, (n) => n.untung - n.mdr));
    expect(a.modal, baris.fold(0, (j, b) => j + (b.modal ?? 0)));
    expect(a.transaksi, nota.where((n) => n.jenis == JenisNota.jual).length);
    expect(
      semua.angka.dibatalkan,
      nota.where((n) => n.jenis == JenisNota.batal).length,
    );
    expect(
      semua.angka.diretur,
      nota.where((n) => n.jenis == JenisNota.retur).length,
    );
    expect(semua.perCara.fold(0, (j, c) => j + c.jumlah), omzet);
    expect(semua.perMasa.fold(0, (j, m) => j + m.omzet), omzet);
    expect(semua.perMasa.fold(0, (j, m) => j + m.nota), nota.length);
    expect(semua.perMasa.fold(0, (j, m) => j + m.untung!), a.untung);

    // Laporan per kasir, dijumlahkan, sama dengan laporan toko.
    final per = [
      for (final s in [toko.pemilik, kasir]) await baca(stafId: s.stafId),
    ];
    expect(per.fold(0, (j, l) => j + l.angka.omzet), omzet);
    expect(per.every((l) => l.angka.transaksi > 0), isTrue);
  }
}

void main() {
  // Satu benih per metode modal. Kalau gagal, benihnya mengulang kejadian yang
  // sama persis.
  for (final (benih, metode) in MetodeToko.values.indexed) {
    test('600 kejadian acak, modal ${metode.nama}, benih $benih', () async {
      final acak = Random(benih);
      var jam = DateTime(2026, 12, 1, 8);
      final toko = await TokoUji.buat(
        () => jam = jam.add(const Duration(milliseconds: 1)),
      );
      final bukti = await toko.bukti();
      final t = _TokoAcak(toko, acak, await toko.staf(Peran.kasir), bukti);
      await toko.pakaiMetode(metode);
      await SimpananPengaturan(toko.data)
          .simpan(toko.tempat, toko.pemilik, SetelanKasir.pembulatan, 100);
      final qris = await toko.caraBayar(JenisBayar.qris);
      await SimpananCaraBayar(toko.data).ubah(
        toko.tempat,
        toko.pemilik,
        qris.id,
        aktif: true,
        mdrPersen: 70,
        mdrRupiah: 100,
      );
      for (var i = 0; i < 8; i++) {
        final dihitung = i > 0;
        final id = await toko.barangBaru(
          'Barang $i',
          hargaBeli: i == 1 ? 0 : t.antara(10, 9000),
          stok: dihitung ? 20000 : 0,
          dihitung: dihitung,
        );
        t.barang.add(id);
        if (dihitung) t.stok[id] = 20000;
      }
      for (final nama in ['Bu Rina', 'Pak Budi', 'Bu Siti']) {
        t.pelanggan.add(await toko.pelanggan(nama));
      }

      for (var i = 1; i <= 600; i++) {
        jam = jam.add(Duration(minutes: t.antara(1, 60)));
        await switch (acak.nextInt(100)) {
          < 50 => t.jual(),
          < 70 => t.kembalikan(),
          < 85 => t.ubahStok(),
          < 88 => t.perbaikiHarga(),
          < 97 => t.urusShift(),
          _ => t.jual(mati: true),
        };
        if (i % 25 == 0) {
          await t.cocokkan('benih $benih, sesudah kejadian ke-$i');
        }
      }
      // Kembalikan semua yang tersisa. Omzetnya tinggal biaya lain dari nota
      // yang diretur, karena biaya lain hanya kembali kalau dibatalkan.
      await t.cocokkanLaporan();
      for (final n in t.dijual) {
        final k = await toko.keadaan(n);
        if (k.bisaDiretur) t.catatNota(await toko.retur(n, k.sisa));
      }
      await t.cocokkan('benih $benih, semua diretur');
      await t.cocokkanLaporan();
      final biaya = await toko.data
          .customSelect('SELECT coalesce(sum(biaya_lain), 0) AS j FROM nota')
          .getSingle();
      expect(t.omzet, biaya.read<int>('j'));

      // Semua jenis kejadian benar-benar terjadi.
      expect(t.kejadian.keys, hasLength(12), reason: '${t.kejadian}');
      expect(t.dijual.length, greaterThan(250));
    });
  }
}
