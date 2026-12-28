import 'dart:io';
import 'dart:math';

import 'package:drift/drift.dart' show ApplyInterceptor;
import 'package:flutter_test/flutter_test.dart';
import 'package:kasir/data/cadangan/berkas_cadangan.dart';
import 'package:kasir/data/cadangan/ruang_nota.dart';
import 'package:kasir/data/cadangan/salinan_data.dart';
import 'package:kasir/data/cadangan/tempat_cadangan.dart';
import 'package:kasir/data/data_kasirio.dart';
import 'package:kasir/data/simpanan/simpanan_pengaturan.dart';
import 'package:kasir/data/simpanan/simpanan_toko.dart';
import 'package:kasir/data/simpanan/umum.dart';
import 'package:kasir/data/tabel/cadangan.dart';
import 'package:kasir/data/tabel/pengaturan.dart';
import 'package:sqlite3/sqlite3.dart';

import '../alat_data.dart';
import '../alat_jualan.dart';
import '../alat_nota.dart';
import 'alat_cadangan.dart';

final _waktu = DateTime.utc(2026, 12, 26, 13, 15);

void main() {
  const versi = DataKasirio.versiTabel;

  Future<File> cadangkan(TempatCadangan lama, {String? sandi}) async =>
      (await lama.buat(
        nama: 'a.kasirio',
        waktu: _waktu,
        kataSandi: sandi,
      ))!.file;

  /// Data kosong yang sedang terbuka, seperti di layar Pembuka.
  Future<DataKasirio> kosong(TempatCadangan tempat) async {
    final data = await bukaDataKasirio(tempat.folder);
    addTearDown(data.close);
    return data;
  }

  Future<DataKasirio> kembalikan(
    TempatCadangan baru,
    File file, {
    String? sandi,
    Random? acak,
  }) async {
    final lama = await kosong(baru);
    await baru.periksa(file, versiTabel: versi, kataSandi: sandi);
    await baru.pakai(tutupData: lama.close, acak: acak);
    final data = await bukaDataKasirio(baru.folder);
    addTearDown(data.close);
    return data;
  }

  /// Mengubah database di dalam file cadangan.
  Future<File> palsukan(
    TempatCadangan tempat,
    File file,
    String perintah,
  ) async {
    final db = File('${tempat.folder}/palsu.db');
    await bukaBungkus(file, db);
    sqlite3.open(db.path)
      ..execute(perintah)
      ..close();
    final palsu = File('${tempat.folder}/palsu.kasirio');
    await bungkusCadangan(db, palsu);
    return palsu;
  }

  for (final sandi in [null, 'rahasia toko']) {
    test('simpan lalu kembalikan: isinya sama persis, '
        '${sandi == null ? 'polos' : 'terkunci'}', () async {
      final lama = await folderUji();
      final toko = await tokoDiFile(lama);
      final file = await cadangkan(lama, sandi: sandi);
      await toko.data.close();
      final sebelum = isiTabel(lama.database, tanpa: {...tabelTidakIkut});

      final baru = await folderUji();
      final data = await kembalikan(baru, file, sandi: sandi);
      await data.close();

      final sesudah = isiTabel(baru.database, tanpa: {...tabelTidakIkut});
      expect(sesudah.keys, sebelum.keys);
      const bertambah = {'perangkat', 'aktivitas'};
      for (final tabel in sebelum.keys) {
        if (bertambah.contains(tabel)) {
          expect(sesudah[tabel], hasLength(sebelum[tabel]!.length + 1));
          for (final baris in sebelum[tabel]!) {
            expect(sesudah[tabel], contains(equals(baris)), reason: tabel);
          }
        } else {
          expect(sesudah[tabel], sebelum[tabel], reason: tabel);
        }
      }
      expect(sebelum['nota'], hasLength(2));
      final db = sqlite3.open(baru.database.path);
      expect(db.userVersion, versi);
      expect(db.select('PRAGMA foreign_key_check'), isEmpty);
      expect(db.select('PRAGMA integrity_check').single.values, ['ok']);
      db.close();
      expect(Directory('${baru.folder}/pulih').existsSync(), isFalse);
    });
  }

  test('ringkasan isi, dan data perangkat asal tidak ikut', () async {
    final lama = await folderUji();
    final toko = await tokoDiFile(lama, nota: 3);
    await toko.data.customStatement(
      "UPDATE barang SET dihapus_pada = 1 WHERE nama = 'Teh Celup'",
    );
    final file = await cadangkan(lama);
    final baru = await folderUji();
    final isi = await baru.periksa(file, versiTabel: versi);
    expect(
      (isi.toko, isi.waktu, isi.barang, isi.pelanggan, isi.nota),
      ('Toko Kenanga', _waktu, 1, 1, 3),
    );
    final calon = isiTabel(File('${baru.folder}/pulih/calon.db'));
    for (final tabel in tabelTidakIkut) {
      expect(calon[tabel], isEmpty, reason: tabel);
    }
    // Yang asli tidak berubah.
    expect(await toko.banyak('perangkat_ini'), 1);
  });

  test('salinan utuh walaupun kasir sedang menyimpan nota', () async {
    final lama = await folderUji();
    final toko = await tokoDiFile(lama, nota: 20);
    final gula = await toko.barang('Gula Merah');
    var jalan = true;
    var ditulis = 0;
    final jualan = () async {
      while (jalan) {
        await toko.jualNota(toko.isiKeranjang([toko.baris(gula)]));
        ditulis++;
      }
    }();
    final file = await cadangkan(lama);
    // Dibuka lagi selagi masih ada yang menulis.
    final baru = await folderUji();
    final isi = await baru.periksa(file, versiTabel: versi);
    jalan = false;
    await jualan;
    expect(ditulis, greaterThan(0));
    expect(isi.nota, inInclusiveRange(20, 20 + ditulis));
    final calon = sqlite3.open('${baru.folder}/pulih/calon.db');
    // Setiap nota ada bersama baris dan pembayarannya.
    expect(
      calon.select(
        'SELECT 1 FROM nota WHERE id NOT IN (SELECT nota_id FROM nota_baris) '
        'OR id NOT IN (SELECT nota_id FROM nota_bayar)',
      ),
      isEmpty,
    );
    expect(
      calon
          .select('SELECT count(DISTINCT nota_id) n FROM nota_baris')
          .single['n'],
      isi.nota,
    );
    calon.close();
  });

  test('perangkat baru: kode baru, terkunci, pengaturan ikut, dan nomor nota '
      'tidak kembar', () async {
    final lama = await folderUji();
    final toko = await tokoDiFile(lama);
    final setelan = Setelan.nyala('contoh', Lingkup.perangkat, bawaan: false);
    await SimpananPengaturan(toko.data)
        .simpan(toko.tempat, toko.pemilik, setelan, true);
    final file = await cadangkan(lama);

    final nomor = <String>{};
    final kode = <String>{};
    // Cadangan yang sama dipakai di dua perangkat.
    for (final benih in [1, 2]) {
      final baru = await folderUji();
      final data = await kembalikan(baru, file, acak: Random(benih));
      final tempat = (await SimpananToko(data).tempat())!;
      expect(tempat.tokoId, toko.tempat.tokoId);
      expect(tempat.perangkatId, isNot(toko.tempat.perangkatId));
      expect(
        (await data.select(data.tabelPerangkatIni).getSingle()).stafId,
        isNull,
        reason: 'pemilik punya PIN',
      );
      expect(await SimpananPengaturan(data).ambil(tempat, setelan), isTrue);
      final perangkat = await (data.select(
        data.tabelPerangkat,
      )..where((t) => t.id.equals(tempat.perangkatId))).getSingle();
      expect(perangkat.kode, matches(r'^[B-HJ-NP-Z][1-9]\d$'));
      kode.add(perangkat.kode);
      final uji = TokoUji.dari(data, tempat, toko.pemilik);
      for (var i = 0; i < 2; i++) {
        final nota = await uji.jualNota(uji.isiKeranjang([uji.baris(null)]));
        expect(nota.nota.nomor, contains('-${perangkat.kode}-'));
      }
      for (final n in await data.select(data.tabelNota).get()) {
        nomor.add(n.nomor);
      }
    }
    expect(kode, hasLength(2));
    // Dua nota lama, dan dua dari setiap perangkat.
    expect(nomor, hasLength(6));
  });

  test('tanpa PIN, pemilik langsung bertugas', () async {
    final lama = await folderUji();
    final toko = await tokoDiFile(lama);
    await toko.data.customStatement('UPDATE staf SET pin_hash = NULL');
    final data = await kembalikan(await folderUji(), await cadangkan(lama));
    final ini = await data.select(data.tabelPerangkatIni).getSingle();
    expect(ini.stafId, toko.pemilik.stafId);
  });

  group('ditolak tanpa mengubah data:', () {
    Future<void> periksaDitolak(
      Future<File> Function(TempatCadangan tempat, File utuh) ubah,
      Matcher jenis,
    ) async {
      final lama = await folderUji();
      await tokoDiFile(lama);
      final file = await ubah(lama, await cadangkan(lama));
      final baru = await folderUji();
      final data = await kosong(baru);
      await expectLater(() async {
        await baru.periksa(file, versiTabel: versi);
        await baru.pakai(tutupData: data.close);
      }, throwsA(jenis));
      expect(await data.select(data.tabelToko).get(), isEmpty);
      await SimpananToko(data).buat(nama: 'Toko Melati');
    }

    test(
      'file rusak',
      () => periksaDitolak((_, f) async {
        final isi = await f.readAsBytes();
        return f.writeAsBytes(isi..[isi.length ~/ 2] ^= 0xFF);
      }, isA<CadanganRusak>()),
    );

    test(
      'versi lebih baru',
      () => periksaDitolak(
        (t, f) => palsukan(t, f, 'PRAGMA user_version = ${versi + 1}'),
        isA<CadanganLebihBaru>(),
      ),
    );

    test(
      'database lain',
      () => periksaDitolak(
        (t, f) => palsukan(t, f, 'DROP TABLE cadangan_info'),
        isA<BukanCadangan>(),
      ),
    );

    test(
      'rujukan yang hilang',
      () => periksaDitolak(
        (t, f) =>
            palsukan(t, f, 'PRAGMA foreign_keys = OFF; DELETE FROM pelanggan;'),
        isA<CadanganRusak>(),
      ),
    );

    test(
      'penjaga titipan',
      () => periksaDitolak(
        (t, f) => palsukan(
          t,
          f,
          'CREATE TRIGGER titipan AFTER INSERT ON nota BEGIN '
          'DELETE FROM keranjang; END',
        ),
        isA<CadanganRusak>(),
      ),
    );

    test(
      'penjaga yang hilang',
      () => periksaDitolak(
        (t, f) => palsukan(t, f, 'DROP TRIGGER nota_tidak_diubah'),
        isA<CadanganRusak>(),
      ),
    );

    test(
      'gagal di tengah penyiapan',
      () => periksaDitolak(
        (t, f) => palsukan(
          t,
          f,
          "UPDATE staf SET peran = 'kasir' WHERE peran = 'pemilik'",
        ),
        isA<CadanganRusak>(),
      ),
    );
  });

  test('gagal saat database ditutup: data lama tetap ada', () async {
    final lama = await folderUji();
    await tokoDiFile(lama);
    final file = await cadangkan(lama);
    final baru = await folderUji();
    final data = await kosong(baru);
    await baru.periksa(file, versiTabel: versi);
    await expectLater(
      baru.pakai(tutupData: () => throw StateError('mati')),
      throwsStateError,
    );
    expect(await data.select(data.tabelToko).get(), isEmpty);
    await data.close();

    // Aplikasi dibuka lagi: sisanya dibuang, dan bisa diulang.
    final lagi = await kosong(baru);
    expect(Directory('${baru.folder}/pulih').existsSync(), isFalse);
    expect(await SimpananToko(lagi).tempat(), isNull);
    await lagi.close();
    expect(
      await SimpananToko(await kembalikan(baru, file)).tempat(),
      isNotNull,
    );
  });

  test('perangkat yang sudah punya toko tidak pernah ditimpa', () async {
    final lama = await folderUji();
    await tokoDiFile(lama);
    final file = await cadangkan(lama);
    final baru = await folderUji();
    final toko = await tokoDiFile(baru, nota: 1);
    await baru.periksa(file, versiTabel: versi);
    await expectLater(
      baru.pakai(tutupData: toko.data.close),
      ditolak('Toko sudah ada di perangkat ini. Datanya tidak diubah.'),
    );
    expect(isiTabel(baru.database)['nota'], hasLength(1));
  });

  test('belum ada toko: tidak ada cadangan', () async {
    final baru = await folderUji();
    expect(await baru.buat(nama: 'a.kasirio', waktu: _waktu), isNull);
    await kosong(baru);
    expect(await baru.buat(nama: 'a.kasirio', waktu: _waktu), isNull);
  });

  group('sebelum versi baru:', () {
    Future<TempatCadangan> versiSatu() async {
      final tempat = await folderUji();
      sqlite3.open(tempat.database.path)
        ..execute(File('test/data/contoh_versi_1.sql').readAsStringSync())
        ..close();
      return tempat;
    }

    test('dicadangkan dulu, dicatat, dan bisa dikembalikan', () async {
      final tempat = await versiSatu();
      final sebelum = isiTabel(tempat.database, tanpa: {...tabelTidakIkut});
      final data = await kosong(tempat);
      final catatan = await data.select(data.tabelCadanganCatatan).getSingle();
      expect(catatan.jenis, JenisCadangan.otomatis);
      expect(catatan.namaFile, 'sebelum-versi-2.kasirio');
      final file = (await tempat.otomatis()).single;
      expect(file.ukuran, catatan.ukuranByte);

      // Isinya masih versi 1, dan sama dengan sebelum diperbarui.
      final baru = await folderUji();
      final isi = await baru.periksa(file.file, versiTabel: versi);
      expect((isi.toko, isi.nota), ('Toko Kenanga', 0));
      final calon = isiTabel(
        File('${baru.folder}/pulih/calon.db'),
        tanpa: {...tabelTidakIkut, tabelKeterangan},
      );
      expect(calon, sebelum);
      final pulih = await kembalikan(baru, file.file);
      expect((await pulih.select(pulih.tabelToko).getSingle()).nama, isi.toko);
      expect(await pulih.select(pulih.tabelCaraBayar).get(), hasLength(4));
    });

    test('dibuka lagi atau dipasang baru: tidak dicadangkan', () async {
      final tempat = await versiSatu();
      await (await kosong(tempat)).close();
      final file = (await tempat.otomatis()).single.file;
      await file.delete();
      await (await kosong(tempat)).close();
      expect(await tempat.otomatis(), isEmpty);
      final baru = await folderUji();
      await kosong(baru);
      expect(await baru.otomatis(), isEmpty);
    });

    test('kalau cadangannya gagal, datanya tidak diubah', () async {
      final tempat = await versiSatu();
      final sebelum = isiTabel(tempat.database);
      // Tempat cadangannya terhalang file.
      final halangan = File('${tempat.folder}/cadangan-otomatis');
      await halangan.writeAsString('x');
      await expectLater(
        bukaDataKasirio(tempat.folder),
        throwsA(isA<FileSystemException>()),
      );
      expect(isiTabel(tempat.database), sebelum);
      final db = sqlite3.open(tempat.database.path);
      expect(db.userVersion, 1);
      db.close();
    });
  });

  test('hanya cadangan otomatis lama yang dihapus', () async {
    final tempat = await folderUji();
    final folder = Directory('${tempat.folder}/cadangan-otomatis');
    await folder.create();
    for (final (i, nama) in ['a', 'b', 'c'].indexed) {
      final f = File('${folder.path}/$nama.kasirio');
      await f.writeAsString(nama);
      await f.setLastModified(DateTime(2026, 12, 10 + i));
    }
    await tempat.hapusOtomatisLama();
    expect(await (await tempat.otomatis()).single.file.readAsString(), 'c');
  });

  group('ruang khusus nota:', () {
    test('disisihkan, dilepas sepotong, dan diisi lagi', () async {
      final tempat = await folderUji();
      final ruang = RuangNota(tempat.folder, ukuran: 1000, potongan: 400);
      await ruang.sisihkan(batasRuangGenting + 999);
      expect(await ruang.tersisih(), 0, reason: 'perangkat jadi genting');
      await ruang.sisihkan(batasRuangGenting + 1000);
      expect(await ruang.tersisih(), 1000);
      expect(await ruang.bebaskan(), isTrue);
      expect(await ruang.tersisih(), 600);
      await ruang.sisihkan(batasRuangSedikit);
      expect(await ruang.tersisih(), 1000);
      for (var i = 0; i < 3; i++) {
        expect(await ruang.bebaskan(), isTrue);
      }
      expect(await ruang.bebaskan(), isFalse);
    });

    /// Database yang dibatasi jumlah halamannya, seperti disk yang penuh.
    Future<(TokoUji, int Function())> tokoPenuh(int potongan) async {
      final tempat = await folderUji();
      final awal = await tokoDiFile(tempat);
      await awal.data.close();
      final sisa = [for (var i = 0; i < potongan; i++) i];
      late final DataKasirio data;
      Future<int> halaman() async =>
          (await data.customSelect('PRAGMA page_count').getSingle())
                  .data
                  .values
                  .single
              as int;
      Future<bool> bebaskan() async {
        if (sisa.isEmpty) return false;
        sisa.removeLast();
        await data.customStatement(
          'PRAGMA max_page_count = ${await halaman() + 30}',
        );
        return true;
      }

      data = DataKasirio(
        bukaFile(tempat.database).interceptWith(PenjagaRuang(bebaskan)),
        bebaskanRuang: bebaskan,
      );
      addTearDown(data.close);
      await data.customStatement('PRAGMA max_page_count = ${await halaman()}');
      return (TokoUji.dari(data, awal.tempat, awal.pemilik), () => sisa.length);
    }

    test(
      'nota tetap tersimpan sekali saat penuh, lalu jujur kalau habis',
      () async {
        final (toko, sisa) = await tokoPenuh(2);
        final awal = await toko.banyak('nota');
        var berhasil = 0;
        Object? gagal;
        while (gagal == null && berhasil < 2000) {
          try {
            await toko.jualNota(toko.isiKeranjang([toko.baris(null)]));
            berhasil++;
          } on Object catch (e) {
            gagal = e;
          }
        }
        expect(gagal, isA<PenyimpananPenuh>());
        expect(sisa(), 0);
        expect(berhasil, greaterThan(20));
        expect(await toko.banyak('nota'), awal + berhasil);
        expect(await toko.banyak('nota_baris'), awal + berhasil);
        expect(
          (await toko.data.customSelect('PRAGMA integrity_check').getSingle())
              .data
              .values,
          ['ok'],
        );
        // Setelah pemilik mengosongkan ruang, jualan jalan lagi.
        await toko.data.customStatement('PRAGMA max_page_count = 1000000');
        await toko.jualNota(toko.isiKeranjang([toko.baris(null)]));
        expect(await toko.banyak('nota'), awal + berhasil + 1);
      },
    );

    test('simpanan di luar transaksi juga dijaga', () async {
      final (toko, sisa) = await tokoPenuh(1);
      final panjang = 'x' * 60000;
      await toko.data.customUpdate(
        "UPDATE toko SET motto = '$panjang'",
        updates: {toko.data.tabelToko},
      );
      expect(sisa(), 0);
      await expectLater(
        toko.data.customUpdate("UPDATE toko SET motto = '${panjang * 4}'"),
        throwsA(isA<PenyimpananPenuh>()),
      );
    });

    test('kesalahan lain tidak dianggap penuh', () async {
      final (toko, sisa) = await tokoPenuh(1);
      await expectLater(
        toko.data.transaction<void>(() => throw const TidakBisaDisimpan('x')),
        ditolak('x'),
      );
      expect(sisa(), 1);
    });
  });
}
