import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

import 'package:cryptography/cryptography.dart';
import 'package:cryptography/dart.dart';

/// Akhiran nama file cadangan.
const akhiranCadangan = '.kasirio';

const _tanda = 'KASIRIO-CADANGAN';

/// Bentuk bungkusnya, bukan versi tabel di dalamnya.
const versiBerkasCadangan = 1;

const _polos = 0;
const _terkunci = 1;
const _panjangKepala = _tanda.length + 2;
const _panjangGaram = 16;
const _panjangAcak = 7;
const _panjangSegel = 16;
const _panjangSidik = 32;

/// Garam, memori, putaran, awalan nomor blok, dan segel pemeriksa kata sandi.
const _panjangKunci = _panjangGaram + 4 + 1 + _panjangAcak + _panjangSegel;
const _blok = 64 * 1024;

/// Data toko sebesar ini tidak masuk akal. Menahan file jebakan yang kecil
/// tetapi mengembang sampai penyimpanan penuh.
const _isiTerbesar = 4 * 1024 * 1024 * 1024;

/// Sama untuk semua file baru. Ukurannya ikut tertulis di file, jadi bisa
/// dinaikkan nanti.
const _memoriKunci = 32768;
const _putaranKunci = 3;

/// File cadangan ditolak. Data di perangkat tidak disentuh.
sealed class CadanganDitolak implements Exception {
  const CadanganDitolak();
}

/// Bukan file cadangan Kasirio.
class BukanCadangan extends CadanganDitolak {
  const BukanCadangan();
}

/// Isinya berubah atau terpotong, misalnya karena pengirimannya terputus.
class CadanganRusak extends CadanganDitolak {
  const CadanganRusak();
}

/// Dibuat dengan Kasirio yang lebih baru dari yang terpasang.
class CadanganLebihBaru extends CadanganDitolak {
  const CadanganLebihBaru();
}

/// Terkunci, dan kata sandinya belum diisi atau salah.
class KataSandiCadangan extends CadanganDitolak {
  const KataSandiCadangan({required this.salah});

  final bool salah;
}

/// Mengecilkan [sumber] dan menulisnya ke [tujuan], terkunci kalau
/// [kataSandi] diisi.
///
/// Bentuk filenya: tanda, versi, dan jenis, lalu
/// - polos: isi dan sidik SHA-256 dari semua yang di depannya, atau
/// - terkunci: garam dan ukuran Argon2id, lalu blok 64 KiB ChaCha20-Poly1305.
///   Nomor blok dan tanda blok terakhir ikut disegel, jadi file yang
///   dipotong atau ditukar urutannya ketahuan.
Future<void> bungkusCadangan(
  File sumber,
  File tujuan, {
  String? kataSandi,
}) async {
  final keluar = await tujuan.open(mode: FileMode.write);
  try {
    final penulis = kataSandi == null
        ? _PenulisPolos(keluar)
        : await _PenulisTerkunci.buat(keluar, kataSandi);
    final kecil = _Penampung();
    final pengecil = gzip.encoder.startChunkedConversion(kecil);
    final masuk = await sumber.open();
    try {
      while (true) {
        final bagian = await masuk.read(_blok);
        if (bagian.isEmpty) break;
        pengecil.add(bagian);
        await penulis.tambah(kecil.ambil());
      }
    } finally {
      await masuk.close();
    }
    pengecil.close();
    await penulis.tambah(kecil.ambil());
    await penulis.tutup();
    await keluar.flush();
  } finally {
    await keluar.close();
  }
}

/// Kebalikan [bungkusCadangan]. Melempar [CadanganDitolak] kalau filenya tidak
/// bisa dipakai. [tujuan] bisa berisi sebagian kalau gagal.
Future<void> bukaBungkus(File sumber, File tujuan, {String? kataSandi}) async {
  final masuk = await sumber.open();
  try {
    final panjang = await masuk.length();
    final kepala = await masuk.read(_panjangKepala);
    if (kepala.length < _panjangKepala ||
        latin1.decode(kepala.sublist(0, _tanda.length)) != _tanda) {
      throw const BukanCadangan();
    }
    if (kepala[_tanda.length] > versiBerkasCadangan) {
      throw const CadanganLebihBaru();
    }
    final isi = switch (kepala[_tanda.length + 1]) {
      _polos => _bacaPolos(masuk, kepala, panjang),
      _terkunci => _bacaTerkunci(masuk, kepala, panjang, kataSandi),
      _ => throw const CadanganRusak(),
    };
    final keluar = await tujuan.open(mode: FileMode.write);
    try {
      final besar = _Penampung();
      final pembesar = gzip.decoder.startChunkedConversion(besar);
      var ditulis = 0;
      Future<void> tulis() async {
        final bagian = besar.ambil();
        ditulis += bagian.length;
        if (ditulis > _isiTerbesar) throw const CadanganRusak();
        await keluar.writeFrom(bagian);
      }

      await for (final bagian in isi) {
        pembesar.add(bagian);
        await tulis();
      }
      pembesar.close();
      await tulis();
      await keluar.flush();
    } on FormatException {
      throw const CadanganRusak();
    } finally {
      await keluar.close();
    }
  } finally {
    await masuk.close();
  }
}

Stream<Uint8List> _bacaPolos(
  RandomAccessFile masuk,
  Uint8List kepala,
  int panjang,
) async* {
  var sisa = panjang - kepala.length - _panjangSidik;
  if (sisa <= 0) throw const CadanganRusak();
  final sidik = const DartSha256().newHashSink()..add(kepala);
  while (sisa > 0) {
    final bagian = await masuk.read(min(sisa, _blok));
    if (bagian.isEmpty) throw const CadanganRusak();
    sidik.add(bagian);
    sisa -= bagian.length;
    yield bagian;
  }
  sidik.close();
  final tertulis = await masuk.read(_panjangSidik);
  if (!_sama(sidik.hashSync().bytes, tertulis)) throw const CadanganRusak();
}

Stream<Uint8List> _bacaTerkunci(
  RandomAccessFile masuk,
  Uint8List awal,
  int panjang,
  String? kataSandi,
) async* {
  final kunciBytes = await masuk.read(_panjangKunci);
  if (kunciBytes.length < _panjangKunci) throw const CadanganRusak();
  if (kataSandi == null) throw const KataSandiCadangan(salah: false);
  final angka = ByteData.sublistView(kunciBytes);
  final memori = angka.getUint32(_panjangGaram);
  final putaran = angka.getUint8(_panjangGaram + 4);
  // File jebakan bisa meminta memori sebesar-besarnya.
  if (memori < 8 || memori > 131072 || putaran < 1 || putaran > 10) {
    throw const CadanganRusak();
  }
  const awalSegel = _panjangKunci - _panjangSegel;
  final kepala = Uint8List.fromList([
    ...awal,
    ...kunciBytes.sublist(0, awalSegel),
  ]);
  final sandi = _Sandi(
    await _kunci(
      kataSandi,
      kunciBytes.sublist(0, _panjangGaram),
      memori,
      putaran,
    ),
    kunciBytes.sublist(_panjangGaram + 5, awalSegel),
    kepala,
  );
  try {
    await sandi.bukaSegel(kunciBytes.sublist(awalSegel));
  } on SecretBoxAuthenticationError {
    throw const KataSandiCadangan(salah: true);
  }

  var sisa = panjang - awal.length - _panjangKunci;
  if (sisa <= _panjangSegel) throw const CadanganRusak();
  for (var nomor = 0; sisa > 0; nomor++) {
    final bagian = await masuk.read(min(sisa, _blok + _panjangSegel));
    if (bagian.length <= _panjangSegel) throw const CadanganRusak();
    sisa -= bagian.length;
    final Uint8List terbuka;
    try {
      terbuka = await sandi.buka(bagian, nomor, terakhir: sisa == 0);
    } on SecretBoxAuthenticationError {
      throw const CadanganRusak();
    }
    yield terbuka;
  }
}

abstract interface class _Penulis {
  Future<void> tambah(Uint8List isi);
  Future<void> tutup();
}

List<int> _kepala(int jenis) => [
  ...latin1.encode(_tanda),
  versiBerkasCadangan,
  jenis,
];

class _PenulisPolos implements _Penulis {
  _PenulisPolos(this._keluar);

  final RandomAccessFile _keluar;
  final _sidik = const DartSha256().newHashSink();
  bool _mulai = false;

  Future<void> _tulis(List<int> isi) async {
    _sidik.add(isi);
    await _keluar.writeFrom(isi);
  }

  @override
  Future<void> tambah(Uint8List isi) async {
    if (!_mulai) {
      _mulai = true;
      await _tulis(_kepala(_polos));
    }
    await _tulis(isi);
  }

  @override
  Future<void> tutup() async {
    _sidik.close();
    await _keluar.writeFrom(_sidik.hashSync().bytes);
  }
}

class _PenulisTerkunci implements _Penulis {
  _PenulisTerkunci._(this._keluar, this._sandi);

  static Future<_PenulisTerkunci> buat(
    RandomAccessFile keluar,
    String kataSandi,
  ) async {
    final acak = Random.secure();
    Uint8List angkaAcak(int panjang) => Uint8List.fromList([
      for (var i = 0; i < panjang; i++) acak.nextInt(256),
    ]);
    final garam = angkaAcak(_panjangGaram);
    final awalan = angkaAcak(_panjangAcak);
    final ukuran = ByteData(5)
      ..setUint32(0, _memoriKunci)
      ..setUint8(4, _putaranKunci);
    final kepala = Uint8List.fromList([
      ..._kepala(_terkunci),
      ...garam,
      ...ukuran.buffer.asUint8List(),
      ...awalan,
    ]);
    final sandi = _Sandi(
      await _kunci(kataSandi, garam, _memoriKunci, _putaranKunci),
      awalan,
      kepala,
    );
    await keluar.writeFrom(kepala);
    await keluar.writeFrom(await sandi.segel());
    return _PenulisTerkunci._(keluar, sandi);
  }

  final RandomAccessFile _keluar;
  final _Sandi _sandi;
  final _tunggu = BytesBuilder(copy: false);
  int _nomor = 0;

  /// Blok terakhir ditahan, karena tandanya berbeda.
  @override
  Future<void> tambah(Uint8List isi) async {
    _tunggu.add(isi);
    if (_tunggu.length <= _blok) return;
    final semua = _tunggu.takeBytes();
    var mulai = 0;
    for (; semua.length - mulai > _blok; mulai += _blok) {
      await _tulis(
        Uint8List.sublistView(semua, mulai, mulai + _blok),
        terakhir: false,
      );
    }
    _tunggu.add(semua.sublist(mulai));
  }

  @override
  Future<void> tutup() => _tulis(_tunggu.takeBytes(), terakhir: true);

  Future<void> _tulis(Uint8List isi, {required bool terakhir}) async =>
      _keluar.writeFrom(await _sandi.kunci(isi, _nomor++, terakhir: terakhir));
}

/// Mengunci blok demi blok. Nomor blok tidak pernah terpakai dua kali untuk
/// kunci yang sama, karena garamnya baru di setiap file.
class _Sandi {
  _Sandi(this._kunciRahasia, this._awalan, this._kepala);

  static final _cara = DartChacha20.poly1305Aead();
  static const _nomorSegel = 0xFFFFFFFF;

  final SecretKey _kunciRahasia;
  final List<int> _awalan;
  final List<int> _kepala;

  Uint8List _nomor(int nomor, {required bool terakhir}) {
    if (nomor < 0 || nomor > _nomorSegel) throw const CadanganRusak();
    final angka = ByteData(5)
      ..setUint32(0, nomor)
      ..setUint8(4, terakhir ? 1 : 0);
    return Uint8List.fromList([..._awalan, ...angka.buffer.asUint8List()]);
  }

  Future<List<int>> kunci(
    List<int> isi,
    int nomor, {
    required bool terakhir,
  }) async {
    final kotak = await _cara.encrypt(
      isi,
      secretKey: _kunciRahasia,
      nonce: _nomor(nomor, terakhir: terakhir),
      aad: _kepala,
    );
    return [...kotak.cipherText, ...kotak.mac.bytes];
  }

  Future<Uint8List> buka(
    Uint8List isi,
    int nomor, {
    required bool terakhir,
  }) async {
    final batas = isi.length - _panjangSegel;
    final terbuka = await _cara.decrypt(
      SecretBox(
        Uint8List.sublistView(isi, 0, batas),
        nonce: _nomor(nomor, terakhir: terakhir),
        mac: Mac(isi.sublist(batas)),
      ),
      secretKey: _kunciRahasia,
      aad: _kepala,
    );
    return Uint8List.fromList(terbuka);
  }

  /// Membedakan kata sandi yang salah dari isi yang rusak.
  Future<List<int>> segel() => kunci(const [], _nomorSegel, terakhir: false);

  Future<void> bukaSegel(Uint8List segel) =>
      buka(segel, _nomorSegel, terakhir: false);
}

Future<SecretKey> _kunci(
  String kataSandi,
  List<int> garam,
  int memori,
  int putaran,
) => DartArgon2id(
  parallelism: 1,
  memory: memori,
  iterations: putaran,
  hashLength: 32,
  maxIsolates: 0,
).deriveKeyFromPassword(password: kataSandi, nonce: garam);

bool _sama(List<int> a, List<int> b) {
  if (a.length != b.length) return false;
  for (var i = 0; i < a.length; i++) {
    if (a[i] != b[i]) return false;
  }
  return true;
}

/// Menampung hasil gzip sampai ditulis, supaya file besar tidak pernah utuh di
/// memori.
class _Penampung extends ByteConversionSink {
  final _isi = BytesBuilder(copy: false);

  Uint8List ambil() => _isi.takeBytes();

  @override
  void add(List<int> chunk) =>
      _isi.add(chunk is Uint8List ? chunk : Uint8List.fromList(chunk));

  @override
  void close() {}
}
