import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:flutter_test/flutter_test.dart';
import 'package:kasir/data/data_kasirio.dart';
import 'package:kasir/data/setelan_shift.dart';
import 'package:kasir/data/simpanan/daftar_nota.dart';
import 'package:kasir/data/simpanan/isi_laporan.dart';
import 'package:kasir/data/simpanan/pembaca_nota.dart';
import 'package:kasir/data/simpanan/simpanan_pengaturan.dart';
import 'package:kasir/data/tabel/pembayaran.dart';
import 'package:kasir/data/tabel/staf.dart';

import '../alat_barang.dart';
import '../alat_data.dart';
import '../alat_jualan.dart';
import '../alat_nota.dart';
import '../alat_retur.dart';

void main() {
  late TokoUji toko;
  setUp(() async => toko = await TokoUji.buat());

  Future<List<RingkasNota>> daftar({
    String? stafId,
    String teks = '',
    SaringNota saring = SaringNota.semua,
    DateTime? mulai,
    DateTime? sampai,
    int paling = 50,
    String? olehStaf,
    String? cara,
  }) =>
      DaftarNota(toko.data).pantau(toko.tempat, stafId ?? toko.pemilik.stafId, (
        teks: teks,
        stafId: olehStaf,
        cara: cara,
        saring: saring,
        mulai: mulai,
        sampai: sampai,
        paling: paling,
      )).first;

  test('dari yang terbaru, beserta statusnya', () async {
    final a = await toko.jualNota(
      toko.isiKeranjang([
        toko.baris(null, nama: 'Kopi', jumlah: 2000),
        toko.baris(null, nama: 'Teh'),
      ]),
    );
    final b = await toko.jualNota(toko.isiKeranjang([toko.baris(null)]));
    await toko.batalkan(b);
    await toko.retur(a, [1000, 0]);
    var semua = await daftar();
    expect(
      [for (final n in semua) (n.total, n.status)],
      [
        (-1000, StatusNota.selesai),
        (-1000, StatusNota.selesai),
        (1000, StatusNota.dibatalkan),
        (3000, StatusNota.direturSebagian),
      ],
    );
    expect(
      (semua.last.barang, semua.last.banyakBarang, semua.last.caraBayar),
      ('Kopi', 2, 'Tunai'),
    );
    await toko.retur(a, [1000, 1000]);
    semua = await daftar();
    expect(semua.last.status, StatusNota.diretur);
    expect(await daftar(paling: 2), hasLength(2));
    expect(await daftar(saring: SaringNota.retur), hasLength(2));
    expect(await daftar(saring: SaringNota.batal), hasLength(1));
    expect(await daftar(saring: SaringNota.penjualan), hasLength(2));
  });

  test('mencari nomor, pelanggan, dan barang apa adanya', () async {
    final siti = await toko.pelanggan('Bu Siti');
    await toko.jualNota(
      toko.isiKeranjang([
        toko.baris(null, nama: 'Kopi 100%'),
      ], pelangganId: siti),
      bayar: const [],
      kasbon: true,
    );
    final b = await toko.jualNota(
      toko.isiKeranjang([toko.baris(null, nama: 'Teh')]),
    );
    Future<List<int>> cari(String teks) async => [
      for (final n in await daftar(teks: teks)) n.nomorUrut,
    ];
    expect(await cari('siti KOPI'), [1]);
    expect(await cari('100%'), [1]);
    expect(await cari('_'), isEmpty);
    expect(await cari(b.nota.nomor.toLowerCase()), [2]);
    expect(await cari('siti teh'), isEmpty);
    expect(
      [for (final n in await daftar(saring: SaringNota.kasbon)) n.pelanggan],
      ['Bu Siti'],
    );
  });

  test('saringan waktu tidak menyertakan batas akhirnya', () async {
    final a = await toko.jualNota(toko.isiKeranjang([toko.baris(null)]));
    final b = await toko.jualNota(toko.isiKeranjang([toko.baris(null)]));
    expect(
      [
        for (final n in await daftar(mulai: a.nota.waktu, sampai: b.nota.waktu))
          n.id,
      ],
      [a.nota.id],
    );
  });

  test('kasir hanya melihat notanya sendiri', () async {
    final kasir = await toko.staf(Peran.kasir);
    final pengelola = await toko.staf(Peran.pengelola);
    await toko.jualNota(toko.isiKeranjang([toko.baris(null)]));
    final milik = await toko.jualNota(
      toko.isiKeranjang([toko.baris(null)]),
      pelaku: kasir,
    );
    expect(
      [for (final n in await daftar(stafId: kasir.stafId)) n.id],
      [milik.nota.id],
    );
    expect(await daftar(stafId: pengelola.stafId), hasLength(2));
  });

  test('menyaring menurut staf dan cara bayar', () async {
    final kasir = await toko.staf(Peran.kasir);
    final siti = await toko.pelanggan('Bu Siti');
    await toko.jualNota(
      toko.isiKeranjang([toko.baris(null)], pelangganId: siti),
      bayar: [(JenisBayar.tunai, 400)],
      kasbon: true,
    );
    await toko.jualNota(
      toko.isiKeranjang([toko.baris(null)]),
      pelaku: kasir,
      bayar: [(JenisBayar.qris, 1000)],
    );
    final qris = (await toko.caraBayar(JenisBayar.qris)).id;
    final tunai = (await toko.caraBayar(JenisBayar.tunai)).id;
    Future<List<int>> nomor({String? olehStaf, String? cara}) async => [
      for (final n in await daftar(olehStaf: olehStaf, cara: cara)) n.nomorUrut,
    ];
    expect(await nomor(olehStaf: kasir.stafId), [2]);
    expect(await nomor(cara: qris), [2]);
    expect(await nomor(cara: tunai), [1]);
    expect(await nomor(cara: caraKasbon), [1]);
    expect(await nomor(olehStaf: kasir.stafId, cara: tunai), isEmpty);
  });

  test(
    'hitungan yang disembunyikan tidak bocor selama shift berjalan',
    () async {
      final kasir = await toko.staf(Peran.kasir);
      await SimpananPengaturan(toko.data)
          .simpan(toko.tempat, toko.pemilik, SetelanShift.sembunyikan, true);
      final shift = await toko.bukaShift(kasir.stafId);
      await toko.jualNota(
        toko.isiKeranjang([toko.baris(null)]),
        pelaku: kasir,
        bayar: [(JenisBayar.tunai, 1000)],
      );
      var n = (await daftar(stafId: kasir.stafId)).single;
      expect((n.total, n.caraBayar), (null, null));
      expect((await daftar()).single.total, 1000);

      await (toko.data.update(
        toko.data.tabelShift,
      )..where((t) => t.id.equals(shift.id))).write(
        TabelShiftCompanion(
          ditutupPada: Value(toko.data.sekarang()),
          seharusnya: const Value(1000),
          terhitung: const Value(1000),
          ditinggal: const Value(0),
        ),
      );
      n = (await daftar(stafId: kasir.stafId)).single;
      expect((n.total, n.caraBayar), (1000, 'Tunai'));
    },
  );
}
