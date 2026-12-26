import 'package:share_plus/share_plus.dart';

/// Membuka pilihan berbagi milik perangkat, misalnya WhatsApp atau catatan.
Future<void> bagikanTeks(String teks) =>
    SharePlus.instance.share(ShareParams(text: teks));
