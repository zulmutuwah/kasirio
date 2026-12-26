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
