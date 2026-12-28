import 'dart:typed_data';

import 'package:share_plus/share_plus.dart';

/// Membuka pilihan berbagi milik perangkat, misalnya WhatsApp atau catatan.
Future<void> bagikanTeks(String teks) =>
    SharePlus.instance.share(ShareParams(text: teks));

/// Seperti [bagikanTeks], untuk satu gambar PNG.
Future<void> bagikanGambar(Uint8List png, {required String nama}) =>
    SharePlus.instance.share(
      ShareParams(
        files: [XFile.fromData(png, mimeType: 'image/png')],
        fileNameOverrides: ['$nama.png'],
      ),
    );

/// Membagikan satu file. `false` kalau pemilik menutupnya tanpa memilih
/// tujuan. Aplikasi tujuannya tidak memberi tahu apakah kirimannya sampai.
Future<bool> bagikanFile(String jalur) async {
  final hasil = await SharePlus.instance.share(
    ShareParams(files: [XFile(jalur, mimeType: 'application/octet-stream')]),
  );
  return hasil.status == ShareResultStatus.success;
}
