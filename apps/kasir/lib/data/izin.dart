import 'package:inti_dart/inti_dart.dart';

import 'data_kasirio.dart';
import 'tabel/staf.dart';

/// Potongan terbesar tanpa PIN pemilik: 10%. Batas per staf menyusul di
/// tahap 5.
final batasDiskonStaf = Persen(1000);

/// Izin bawaan peran, menurut docs/PRODUK.md. Izin per staf menyusul di
/// tahap 5.
extension IzinPeran on Peran {
  bool get bolehUbahToko => this == Peran.pemilik || this == Peran.pengelola;

  bool get bolehJualan => this != Peran.adminStok;

  /// Diskon baris dan diskon nota. Yang melebihi batas tetap meminta PIN.
  bool get bolehDiskon => this == Peran.pemilik || this == Peran.pengelola;
  bool get bolehUbahHarga => this == Peran.pemilik || this == Peran.pengelola;

  /// Diskon, pajak, dan biaya. Izinnya bernama "Promosi dan poin".
  bool get bolehAturPotongan =>
      this == Peran.pemilik || this == Peran.pengelola;

  /// Khusus pemilik, dan tidak bisa diberikan ke peran lain.
  bool get bolehAturStaf => this == Peran.pemilik;

  /// Isinya seluruh data toko. Khusus pemilik, dengan PIN kalau sudah dibuat.
  bool get bolehSimpanCadangan => this == Peran.pemilik;
}

extension GantikanJualan on Staf {
  /// Bisa melayani pembeli saat pemilik tidak bisa masuk.
  bool get bisaGantikanJualan =>
      aktif && peran != Peran.pemilik && peran.bolehJualan;
}

/// Nota yang sudah jadi. Selain pemilik, setiap tindakannya tetap meminta PIN
/// pemilik.
extension IzinNota on Peran {
  bool get bolehBatalNota => this == Peran.pemilik || this == Peran.pengelola;
  bool get bolehRetur => this == Peran.pemilik || this == Peran.pengelola;

  /// Tanpa izin ini, Daftar Nota hanya berisi notanya sendiri.
  bool get bolehLihatSemuaNota =>
      this == Peran.pemilik || this == Peran.pengelola;
}

/// Shift dan uang laci. Membuka shift mengikuti [IzinPeran.bolehJualan].
extension IzinShift on Peran {
  /// Menutup shift staf lain, dan melihat riwayat semua shift. Yang tidak boleh
  /// hanya melihat shiftnya sendiri.
  bool get bolehKelolaShift => this == Peran.pemilik || this == Peran.pengelola;
}

/// Barang, stok, dan modal. Semua peran boleh melihat stok.
extension IzinBarang on Peran {
  bool get bolehUbahStok => this != Peran.kasir;
  bool get bolehUbahBarang => this != Peran.kasir;
  bool get bolehHapusBarang => this == Peran.pemilik || this == Peran.pengelola;

  /// Harga beli, modal, dan untung. Tanpa izin ini angkanya tidak tampil di
  /// mana pun.
  bool get bolehLihatModal => this == Peran.pemilik || this == Peran.pengelola;

  /// Metode modal dan harga beli lapisan stok. Khusus pemilik, dengan PIN.
  bool get bolehAturModal => this == Peran.pemilik;
}

/// Printer dan struk.
extension IzinStruk on Peran {
  bool get bolehAturPrinter => this == Peran.pemilik || this == Peran.pengelola;

  /// Mencetak, mencetak ulang, dan membagikan struk.
  bool get bolehCetakStruk => bolehJualan;
}

/// Laporan. Modal dan untung di dalamnya tetap mengikuti
/// [IzinBarang.bolehLihatModal].
extension IzinLaporan on Peran {
  bool get bolehLihatLaporan =>
      this == Peran.pemilik || this == Peran.pengelola;
}
