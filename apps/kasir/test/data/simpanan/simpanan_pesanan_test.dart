import 'dart:io';

import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kasir/data/data_kasirio.dart';
import 'package:kasir/data/hitungan_keranjang.dart';
import 'package:kasir/data/simpanan/pembaca_nota.dart';
import 'package:kasir/data/simpanan/simpanan_keranjang.dart';
import 'package:kasir/data/simpanan/simpanan_pesanan.dart';
import 'package:kasir/data/simpanan/simpanan_potongan.dart';
import 'package:kasir/data/simpanan/simpanan_staf.dart';
import 'package:kasir/data/simpanan/simpanan_toko.dart';
import 'package:kasir/data/simpanan/umum.dart';
import 'package:kasir/data/tabel/pesanan.dart';
import 'package:kasir/data/tabel/staf.dart';

import '../alat_data.dart';
import '../alat_jualan.dart';
import '../alat_nota.dart';

const _semua = (teks: '', jenis: null, arsip: false, paling: 100);
const _arsip = (teks: '', jenis: null, arsip: true, paling: 100);
const _sudah = 'Pesanan ini sudah dibayar atau digabung.';

void main() {
  late TokoUji toko;
  late SimpananPesanan pesanan;
  late SimpananKeranjang keranjang;

  setUp(() async {
    toko = await TokoUji.buat();
    pesanan = SimpananPesanan(toko.data);
    keranjang = SimpananKeranjang(toko.data);
  });

  Future<String> tahan(IsiKeranjang isi, {String? nama, String? meja}) =>
      pesanan.tahan(
        toko.tempat,
        toko.pemilik,
        IsiKeranjang(
          isi.keranjang.copyWith(
            nama: nama == null ? const Value.absent() : Value(nama),
            meja: meja == null ? const Value.absent() : Value(meja),
            jenis: meja == null ? null : JenisPesanan.meja,
          ),
          baris: isi.baris,
          biaya: isi.biaya,
        ),
      );

  Future<IsiKeranjang> buka(String id, [IsiKeranjang? sekarang]) =>
      pesanan.buka(
        toko.tempat,
        toko.pemilik,
        id,
        sekarang: sekarang ?? toko.isiKeranjang(const []),
      );

  /// Membayar lewat jalan yang sama dengan layar bayar.
  Future<NotaLengkap> bayar(IsiKeranjang isi) => toko.jualNota(
    isi,
    sekalian: (n) => pesanan.selesaikan(toko.tempat, n.nota),
  );

  Future<List<PesananLengkap>> daftar([SaringPesanan saring = _semua]) =>
      pesanan.cari(toko.tempat, saring);

  Future<int> stok(String barangId) async =>
      (await (toko.data.select(
            toko.data.tabelStok,
          )..where((t) => t.barangId.equals(barangId))).getSingleOrNull())
          ?.jumlah ??
      0;

  Future<Map<String, Object?>> potret() async => {
    ...await toko.potretData(),
    for (final t in ['pesanan_tertahan', 'pesanan_baris', 'pesanan_biaya'])
      t: [
        for (final b in await toko.data.customSelect('SELECT * FROM $t').get())
          b.data,
      ],
  };

  void samaPersis(IsiKeranjang a, IsiKeranjang b) {
    expect(a.keranjang, b.keranjang);
    expect(a.baris, b.baris);
    expect(a.biaya, b.biaya);
  }

  test('isinya sama persis setelah ditahan dan aplikasi mati', () async {
    final folder = await Directory.systemTemp.createTemp('pesanan_uji');
    final berkas = File('${folder.path}/toko.db');
    var data = dataUji(NativeDatabase(berkas));
    final tempat = await SimpananToko(data).buat(nama: 'Toko Kenanga');
    toko = await TokoUji.dariData(data);
    final beras = await toko.barang('Beras', hargaJual: 15000);
    final isi = toko.isiKeranjang(
      [
        toko.baris(beras, jumlah: 667, harga: 15000, nominal: 10000),
        toko.baris(beras, jumlah: 1500, harga: 14000, hargaAsal: 15000),
        toko
            .baris(beras, jumlah: 2000, harga: 15000, diskonPersen: 500)
            .copyWith(catatan: const Value('Dibungkus')),
        toko.baris(null, harga: 7000, diskonRupiah: 500, nama: 'Titipan'),
      ],
      pelangganId: await toko.pelanggan('Bu Rina'),
      diskonRupiah: 1000,
      layanan: 500,
      pajak: 1100,
      catatan: 'Diambil sore',
      biaya: const [('Bungkus', 2000), ('Ongkir', 5000)],
    );
    final asal = IsiKeranjang(
      isi.keranjang.copyWith(
        nama: const Value('Bu Sri'),
        meja: const Value('5'),
        jenis: JenisPesanan.meja,
        namaDiskon: const Value('Langganan'),
        namaPajak: const Value('PPN'),
      ),
      baris: isi.baris,
      biaya: isi.biaya,
    );
    final id = await SimpananPesanan(data).tahan(tempat, toko.pemilik, asal);
    expect(await SimpananKeranjang(data).ambil(tempat), isNull);
    await data.close();

    data = dataUji(NativeDatabase(berkas));
    final dibuka = await SimpananPesanan(data)
        .buka(tempat, toko.pemilik, id, sekarang: toko.isiKeranjang(const []));
    final diharapkan = IsiKeranjang(
      asal.keranjang.copyWith(pesananId: Value(id)),
      baris: asal.baris,
      biaya: asal.biaya,
    );
    samaPersis(dibuka, diharapkan);
    samaPersis((await SimpananKeranjang(data).ambil(tempat))!, diharapkan);
    await data.close();
    await hapusFolder(folder);
  });

  test('stok baru berkurang saat dibayar', () async {
    final teh = await toko.barang('Teh', hargaJual: 5000);
    await toko.stok(teh, 10000);
    final id = await tahan(
      toko.isiKeranjang([toko.baris(teh, jumlah: 3000, harga: 5000)]),
    );
    expect(await stok(teh), 10000);
    final isi = await buka(id);
    expect(await stok(teh), 10000);
    final nota = await bayar(isi);
    expect(await stok(teh), 7000);
    expect(nota.nota.pesananId, id);
    expect(await daftar(), isEmpty);
    expect(await daftar(_arsip), isEmpty);
  });

  test('pesanan tidak bisa dibayar dua kali', () async {
    final teh = await toko.barang('Teh');
    await toko.stok(teh, 10000);
    final id = await tahan(toko.isiKeranjang([toko.baris(teh)]));
    final isi = await buka(id);
    await bayar(isi);
    final sebelum = await potret();
    await expectLater(
      bayar(isi),
      throwsA(
        isA<TidakBisaDisimpan>().having(
          (e) => e.pesan,
          'pesan',
          startsWith('Pesanan ini sudah dibayar atau digabung. Kosongkan'),
        ),
      ),
    );
    expect(await potret(), sebelum);
    await expectLater(buka(id), ditolak(_sudah));
    await expectLater(
      pesanan.arsipkan(toko.tempat, toko.pemilik, id),
      ditolak(_sudah),
    );
  });

  test('mengubah pesanan memperbarui yang lama, bukan membuat baru', () async {
    final id = await tahan(
      toko.isiKeranjang([toko.baris(null), toko.baris(null, harga: 2000)]),
      nama: 'Bu Sri',
    );
    final isi = await buka(id);
    // Ditahan lagi tanpa perubahan tidak menambah catatan.
    await pesanan.tahan(toko.tempat, toko.pemilik, isi);
    expect(
      (await toko.tindakan()).where((t) => t == 'pesanan_diubah'),
      isEmpty,
    );
    await tahan(IsiKeranjang(isi.keranjang, baris: [isi.baris.first]));
    final semua = await daftar();
    expect(semua.single.id, id);
    expect(semua.single.isi.baris, hasLength(1));
    expect(await toko.tindakan(), contains('pesanan_diubah'));
  });

  test('membuka pesanan menahan isi keranjang yang sekarang', () async {
    final a = await tahan(toko.isiKeranjang([toko.baris(null)]), nama: 'A');
    final b = await tahan(toko.isiKeranjang([toko.baris(null)]), nama: 'B');
    // Jualan baru yang belum disimpan.
    final baru = toko.isiKeranjang([toko.baris(null, harga: 9000)]);
    final isiA = await buka(a, baru);
    expect(await daftar(), hasLength(3));
    // Perubahan di pesanan A ikut tersimpan ke A.
    final diubah = IsiKeranjang(
      isiA.keranjang,
      baris: [isiA.baris.single.copyWith(jumlah: 4000)],
    );
    await buka(b, diubah);
    expect(await daftar(), hasLength(3));
    expect(
      (await pesanan.ambil(toko.tempat, a))!.isi.baris.single.jumlah,
      4000,
    );
    // Pesanan yang sudah terbuka tidak dibaca ulang dari simpanan lama.
    expect(identical(await buka(a, diubah), diubah), isTrue);
  });

  test(
    'keranjang dari pesanan yang sudah selesai ditahan sebagai baru',
    () async {
      final id = await tahan(toko.isiKeranjang([toko.baris(null)]));
      final isi = await buka(id);
      await bayar(isi);
      final baru = await pesanan.tahan(toko.tempat, toko.pemilik, isi);
      expect(baru, isNot(id));
      expect((await daftar()).single.id, baru);
    },
  );

  group('Arsip', () {
    test('dihapus lalu dipulihkan dengan isi yang sama', () async {
      final id = await tahan(toko.isiKeranjang([toko.baris(null)]), nama: 'A');
      final asal = (await daftar()).single.isi;
      await pesanan.arsipkan(toko.tempat, toko.pemilik, id);
      expect(await daftar(), isEmpty);
      expect(await pesanan.pantauBanyak(toko.tempat).first, 0);
      samaPersis((await daftar(_arsip)).single.isi, asal);
      await expectLater(
        buka(id),
        ditolak('Pesanan ini ada di Arsip. Pulihkan dulu sebelum dibuka.'),
      );
      await pesanan.pulihkan(toko.tempat, toko.pemilik, id);
      samaPersis((await daftar()).single.isi, asal);
      expect(await pesanan.pantauBanyak(toko.tempat).first, 1);
      expect(
        await toko.tindakan(),
        containsAllInOrder([
          'pesanan_ditahan',
          'pesanan_dihapus',
          'pesanan_dipulihkan',
        ]),
      );
    });

    test('yang sedang dibuka di keranjang ditolak', () async {
      final id = await tahan(toko.isiKeranjang([toko.baris(null)]));
      await buka(id);
      await expectLater(
        pesanan.arsipkan(toko.tempat, toko.pemilik, id),
        ditolak('Pesanan ini sedang dibuka di keranjang. Tahan dulu.'),
      );
    });
  });

  test('cari menurut nama, meja, pelanggan, dan barang', () async {
    await tahan(
      toko.isiKeranjang([toko.baris(null, nama: 'Kopi 100%')]),
      nama: 'Bu Sri',
    );
    await tahan(toko.isiKeranjang([toko.baris(null, nama: 'Teh')]), meja: '12');
    await tahan(
      toko.isiKeranjang([
        toko.baris(null, nama: 'Soto'),
      ], pelangganId: await toko.pelanggan('Pak Budi')),
    );
    Future<List<String>> cari(String teks, [JenisPesanan? jenis]) async => [
      for (final p in await daftar((
        teks: teks,
        jenis: jenis,
        arsip: false,
        paling: 100,
      )))
        p.sebutan,
    ];
    expect(await cari(''), ['Pak Budi', 'Pesanan meja 12', 'Bu Sri']);
    expect(await cari('SRI kopi'), ['Bu Sri']);
    expect(await cari('100%'), ['Bu Sri']);
    expect(await cari('meja 12'), ['Pesanan meja 12']);
    expect(await cari('budi'), ['Pak Budi']);
    expect(await cari('nasi'), isEmpty);
    expect(await cari('', JenisPesanan.meja), ['Pesanan meja 12']);
    expect(await cari('', JenisPesanan.umum), ['Pak Budi', 'Bu Sri']);
  });

  group('pisah nota', () {
    test('berulang sampai habis dengan jumlah tepat', () async {
      final teh = await toko.barang('Teh', hargaJual: 5000);
      final beras = await toko.barang('Beras', hargaJual: 15000);
      await toko.stok(teh, 10000);
      await toko.stok(beras, 10000);
      final asal = await tahan(
        toko.isiKeranjang(
          [
            toko.baris(teh, jumlah: 5000, harga: 5000, diskonRupiah: 500),
            toko.baris(beras, jumlah: 1500, harga: 15000),
            toko.baris(beras, jumlah: 667, harga: 15000, nominal: 10000),
          ],
          diskonPersen: 1000,
          layanan: 500,
          biaya: const [('Bungkus', 2000)],
        ),
        nama: 'Bu Sri',
      );
      final nota = <NotaLengkap>[];
      for (final ambil in [
        [2000, 333, 0],
        [1000, 0, 667],
        [1000, 1000],
      ]) {
        final dipisah = await pesanan.pisah(
          toko.tempat,
          toko.pemilik,
          await buka(asal),
          ambil,
        );
        expect(dipisah.keranjang.nama, 'Bu Sri, dipisah');
        nota.add(await bayar(dipisah));
        // Sisanya tetap menjadi pesanan.
        expect((await daftar()).single.id, asal);
      }
      // Yang dipisah tanpa diskon, layanan, dan biaya.
      expect(nota.first.nota.total, 2 * 5000 + 4995);
      expect(nota[1].nota.total, 5000 + 10000);
      // Sisanya masih memakai pilihan semula.
      final sisa = await buka(asal);
      expect(sisa.baris.map((b) => b.jumlah), [1000, 167]);
      expect(sisa.baris.first.diskonRupiah, 500);
      expect(sisa.keranjang.diskonPersen, 1000);
      expect(sisa.biaya.single.jumlah, 2000);
      nota.add(await bayar(sisa));

      expect(await daftar(), isEmpty);
      expect(await stok(teh), 5000);
      expect(await stok(beras), 10000 - 1500 - 667);
      expect({for (final n in nota) n.nota.pesananId}, hasLength(4));
    });

    test('dari keranjang yang belum ditahan, lalu batal dibayar', () async {
      final keranjangBaru = toko.isiKeranjang([toko.baris(null, jumlah: 3000)]);
      await keranjang.simpan(keranjangBaru);
      final dipisah = await pesanan.pisah(
        toko.tempat,
        toko.pemilik,
        keranjangBaru,
        [1000],
      );
      samaPersis((await keranjang.ambil(toko.tempat))!, dipisah);
      // Keranjangnya dikosongkan, tetapi kedua bagian tetap ada.
      await keranjang.kosongkan(toko.tempat);
      expect(
        [for (final p in await daftar()) p.isi.baris.single.jumlah]..sort(),
        [1000, 2000],
      );
    });

    test('pajak kembali ke bawaan', () async {
      await SimpananPotongan(toko.data).simpanPajak(
        toko.tempat,
        toko.pemilik,
        nama: 'PPN',
        persen: 1100,
        bawaan: true,
      );
      final dipisah = await pesanan.pisah(
        toko.tempat,
        toko.pemilik,
        toko.isiKeranjang([toko.baris(null, jumlah: 2000)], pajak: 500),
        [1000],
      );
      expect(dipisah.keranjang.pajakPersen, 1100);
      expect((await daftar()).map((p) => p.pesanan.pajakPersen).toSet(), {
        500,
        1100,
      });
    });

    test('kosong atau semuanya ditolak tanpa mengubah apa pun', () async {
      final isi = toko.isiKeranjang([toko.baris(null, jumlah: 2000)]);
      await keranjang.simpan(isi);
      final sebelum = await potret();
      await expectLater(
        pesanan.pisah(toko.tempat, toko.pemilik, isi, [0]),
        ditolak('Pilih barang yang dibayar dulu.'),
      );
      await expectLater(
        pesanan.pisah(toko.tempat, toko.pemilik, isi, [2000]),
        ditolak('Semua barang dipilih. Bayar langsung dari keranjang.'),
      );
      expect(await potret(), sebelum);
    });
  });

  group('gabung pesanan', () {
    Future<void> gabung(List<String> id) async => pesanan.gabung(
      toko.tempat,
      toko.pemilik,
      id,
      disetujui: await pesanan.lihatGabung(toko.tempat, id),
    );

    test('harga berbeda dijumlahkan dan kembali ke bawaan', () async {
      final teh = await toko.barang('Teh', hargaJual: 5000);
      final gula = await toko.barang('Gula', hargaJual: 16000);
      await (toko.data.update(toko.data.tabelBarang)
            ..where((t) => t.id.equals(teh)))
          .write(const TabelBarangCompanion(diskonPersen: Value(1000)));
      final a = await tahan(
        toko.isiKeranjang(
          [
            toko
                .baris(teh, jumlah: 2000, harga: 4000, hargaAsal: 5000)
                .copyWith(catatan: const Value('Dingin')),
            toko.baris(gula, jumlah: 500, harga: 14000, hargaAsal: 16000),
            toko.baris(null, harga: 3000, nama: 'Es'),
          ],
          diskonRupiah: 1000,
          biaya: const [('Bungkus', 2000)],
        ),
        nama: 'Bu Sri',
      );
      final b = await tahan(
        toko.isiKeranjang([
          toko.baris(teh, jumlah: 1000, harga: 5500),
          toko.baris(null, harga: 3000, nama: 'Es'),
        ]),
        nama: 'Pak Budi',
        meja: '5',
      );
      final lihat = await pesanan.lihatGabung(toko.tempat, [a, b]);
      expect(lihat.kembaliBawaan, ['Barang uji']);
      await gabung([a, b]);
      final hasil = (await daftar()).single;
      expect(hasil.id, a);
      expect(hasil.sebutan, 'Bu Sri + Pak Budi');
      expect(hasil.pesanan.meja, '5');
      expect(hasil.pesanan.jenis, JenisPesanan.meja);
      final baris = hasil.isi.baris;
      expect(baris, hasLength(4));
      expect((baris[0].jumlah, baris[0].harga), (3000, 5000));
      expect(baris[0].hargaAsal, isNull);
      expect(baris[0].catatan, isNull);
      expect(baris[0].diskonPersen, 1000);
      // Yang hanya ada di satu pesanan tidak berubah.
      expect((baris[1].harga, baris[1].hargaAsal), (14000, 16000));
      expect(hasil.pesanan.diskonRupiah, isNull);
      expect(hasil.isi.biaya, isEmpty);
      expect(hasil.isi.total(kelipatan: 0).total, 13500 + 7000 + 3000 + 3000);
      // Yang kedua tidak bisa muncul lagi dan terjual dua kali.
      expect(await daftar(_arsip), isEmpty);
      await expectLater(buka(b), ditolak(_sudah));
    });

    test('baris menurut nominal tetap utuh kalau tidak dijumlahkan', () async {
      final beras = await toko.barang('Beras', hargaJual: 15000);
      final isi = toko.isiKeranjang([
        toko.baris(beras, jumlah: 667, harga: 15000, nominal: 10000),
      ]);
      final a = await tahan(isi);
      final b = await tahan(toko.isiKeranjang([toko.baris(null)]));
      final c = await tahan(isi);
      expect(
        (await pesanan.lihatGabung(toko.tempat, [
          a,
          b,
        ])).isi.baris.first.nominal,
        10000,
      );
      await gabung([a, b, c]);
      final baris = (await daftar()).single.isi.baris.first;
      expect((baris.jumlah, baris.nominal), (1334, null));
    });

    test('ditolak kalau isinya berubah setelah disetujui', () async {
      final a = await tahan(toko.isiKeranjang([toko.baris(null)]));
      final b = await tahan(toko.isiKeranjang([toko.baris(null)]));
      final lihat = await pesanan.lihatGabung(toko.tempat, [a, b]);
      final isi = await buka(b);
      await expectLater(
        gabung([a, b]),
        ditolak('Pesanan ini sedang dibuka di keranjang. Tahan dulu.'),
      );
      await tahan(
        IsiKeranjang(
          isi.keranjang,
          baris: [isi.baris.single.copyWith(jumlah: 5000)],
        ),
      );
      final sebelum = await potret();
      await expectLater(
        pesanan.gabung(toko.tempat, toko.pemilik, [a, b], disetujui: lihat),
        ditolak(
          'Isi pesanannya baru saja berubah. Periksa lagi sebelum digabung.',
        ),
      );
      expect(await potret(), sebelum);
    });
  });

  group('kegagalan di tengah membatalkan semuanya', () {
    late String a;
    late String b;
    late IsiKeranjang isi;

    setUp(() async {
      a = await tahan(toko.isiKeranjang([toko.baris(null, jumlah: 3000)]));
      b = await tahan(toko.isiKeranjang([toko.baris(null)]));
      isi = await buka(a);
    });

    for (final (nama, gagalDi, kerja)
        in <(String, String, Future<void> Function())>[
          (
            'tahan',
            'DELETE ON keranjang',
            () => tahan(toko.isiKeranjang([toko.baris(null)])),
          ),
          (
            'buka',
            'INSERT ON keranjang',
            () => buka(
              b,
              IsiKeranjang(
                isi.keranjang,
                baris: [isi.baris.single.copyWith(jumlah: 9000)],
              ),
            ),
          ),
          (
            'pisah',
            'INSERT ON keranjang',
            () => pesanan.pisah(toko.tempat, toko.pemilik, isi, [1000]),
          ),
          (
            'hapus',
            'INSERT ON aktivitas',
            () => pesanan.arsipkan(toko.tempat, toko.pemilik, b),
          ),
          ('bayar', 'UPDATE ON pesanan_tertahan', () => bayar(isi)),
        ]) {
      test(nama, () async {
        await toko.data.customStatement(
          "CREATE TRIGGER gagal BEFORE $gagalDi BEGIN "
          "SELECT RAISE(ABORT, 'uji gagal'); END",
        );
        final sebelum = await potret();
        await expectLater(kerja(), ditolakTabel('uji gagal'));
        expect(await potret(), sebelum);
      });
    }

    test('gabung', () async {
      await tahan(isi);
      final lihat = await pesanan.lihatGabung(toko.tempat, [a, b]);
      await toko.data.customStatement(
        "CREATE TRIGGER gagal BEFORE INSERT ON aktivitas BEGIN "
        "SELECT RAISE(ABORT, 'uji gagal'); END",
      );
      final sebelum = await potret();
      await expectLater(
        pesanan.gabung(toko.tempat, toko.pemilik, [a, b], disetujui: lihat),
        ditolakTabel('uji gagal'),
      );
      expect(await potret(), sebelum);
    });
  });

  for (final peran in Peran.values) {
    test('izin ${peran.name}', () async {
      final a = await tahan(
        toko.isiKeranjang([toko.baris(null, jumlah: 2000)]),
      );
      final b = await tahan(toko.isiKeranjang([toko.baris(null)]));
      final lihat = await pesanan.lihatGabung(toko.tempat, [a, b]);
      var pelaku = toko.pemilik;
      if (peran != Peran.pemilik) {
        await toko.isiPinPemilik();
        await SimpananStaf(
          toko.data,
          hash: const HashUji(),
        ).tambah(toko.tempat, toko.pemilik, nama: 'Sari', peran: peran);
        final staf = await (toko.data.select(
          toko.data.tabelStaf,
        )..where((t) => t.nama.equals('Sari'))).getSingle();
        pelaku = Pelaku(staf.id);
      }
      final t = toko.tempat;
      final kosong = toko.isiKeranjang(const []);
      final isi = toko.isiKeranjang([toko.baris(null, jumlah: 2000)]);
      final semua = <Future<void> Function()>[
        () => pesanan.tahan(t, pelaku, isi),
        () => pesanan.gabung(t, pelaku, [a, b], disetujui: lihat),
        () => pesanan.arsipkan(t, pelaku, a),
        () => pesanan.pulihkan(t, pelaku, a),
        () => pesanan.buka(t, pelaku, a, sekarang: kosong),
        () => pesanan.pisah(t, pelaku, isi, [1000]),
      ];
      final sebelum = await potret();
      for (final kerja in semua) {
        if (peran == Peran.adminStok) {
          await expectLater(
            kerja(),
            ditolak('Anda belum punya izin mengubah pesanan.'),
          );
        } else {
          await kerja();
        }
      }
      if (peran == Peran.adminStok) expect(await potret(), sebelum);
    });
  }
}
