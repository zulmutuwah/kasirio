import '../data/tabel/nota.dart';

/// Misalnya "Retur 12". Nomornya nomor urut di struk.
String sebutanNota(JenisNota jenis, int nomorUrut) => switch (jenis) {
  JenisNota.jual || JenisNota.terlewat => 'Nota $nomorUrut',
  JenisNota.retur => 'Retur $nomorUrut',
  JenisNota.batal => 'Pembatalan $nomorUrut',
};
