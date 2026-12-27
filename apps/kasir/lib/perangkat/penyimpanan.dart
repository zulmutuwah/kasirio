import 'package:flutter/services.dart';

const _saluran = MethodChannel('com.kasirio.kasir/penyimpanan');

/// Folder data aplikasi yang tidak ikut cadangan otomatis Android.
///
/// Kalau ikut, data toko terkirim ke akun Google, dan dua perangkat bisa
/// memakai kode perangkat yang sama.
Future<String> folderData() async {
  final folder = await _saluran.invokeMethod<String>('folderData');
  if (folder == null) throw StateError('Folder data tidak ditemukan.');
  return folder;
}

/// Sisa dan ukuran penyimpanan perangkat, dalam byte.
typedef Ruang = ({int bebas, int semua});

/// Kosong kalau tidak bisa dibaca. Pengingatnya tidak tampil, dan yang lain
/// tetap jalan.
Future<Ruang?> bacaRuang() async {
  try {
    final hasil = await _saluran.invokeMapMethod<String, int>('ruang');
    return switch (hasil) {
      {'bebas': final bebas, 'semua': final semua} when semua > 0 => (
        bebas: bebas,
        semua: semua,
      ),
      _ => null,
    };
  } on PlatformException {
    return null;
  } on MissingPluginException {
    return null;
  }
}

/// Halaman penyimpanan di pengaturan perangkat. `false` kalau tidak bisa.
Future<bool> bukaPengaturanPenyimpanan() async {
  try {
    await _saluran.invokeMethod<void>('bukaPengaturan');
    return true;
  } on PlatformException {
    return false;
  } on MissingPluginException {
    return false;
  }
}
