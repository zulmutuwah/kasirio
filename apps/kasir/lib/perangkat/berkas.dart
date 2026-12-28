import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Jendela file milik perangkat, untuk file cadangan.
abstract interface class JendelaBerkas {
  /// Menyalin file yang dipilih ke [tujuan]. `false` kalau dibatalkan.
  Future<bool> pilih(File tujuan);

  /// Menyimpan salinan [asal] di tempat yang dipilih, dengan usulan [nama].
  /// `false` kalau dibatalkan.
  Future<bool> simpan(File asal, {required String nama});
}

class GagalBerkas implements Exception {
  const GagalBerkas({this.penuh = false});

  /// Penyimpanan tujuannya penuh.
  final bool penuh;
}

/// Lewat `JembatanBerkas.kt`.
class JendelaBerkasAndroid implements JendelaBerkas {
  const JendelaBerkasAndroid();

  static const saluran = MethodChannel('com.kasirio.kasir/berkas');

  @override
  Future<bool> pilih(File tujuan) => _panggil('pilih', {'file': tujuan.path});

  @override
  Future<bool> simpan(File asal, {required String nama}) =>
      _panggil('simpan', {'file': asal.path, 'nama': nama});

  Future<bool> _panggil(String nama, Map<String, String> isi) async {
    try {
      return await saluran.invokeMethod<bool>(nama, isi) ?? false;
    } on PlatformException catch (e) {
      throw GagalBerkas(penuh: e.code == 'penuh');
    } on MissingPluginException {
      throw const GagalBerkas();
    }
  }
}

/// Kosong berarti perangkat ini belum bisa, dan tombolnya tidak tampil.
/// Windows menyusul bersama versi Windows.
final penyediaJendelaBerkas = Provider<JendelaBerkas?>(
  (_) => defaultTargetPlatform == TargetPlatform.android
      ? const JendelaBerkasAndroid()
      : null,
);
