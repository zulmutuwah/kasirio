import 'bulat.dart';
import 'persen.dart';

/// Harga jual dari persen untung, dibulatkan ke atas ke kelipatan Rp 100.
///
/// Untungnya dihitung dari [modal]: modal Rp 3.200 dengan untung 20% menjadi
/// Rp 3.840, lalu Rp 3.900.
int hargaDariUntung({required int modal, required Persen untung}) {
  final harga = modal + untung.dari(modal);
  return (harga + 99) ~/ 100 * 100;
}

/// Untung satu satuan sebagai persen dari [modal], dibulatkan ke persen
/// terdekat. Kosong kalau modalnya nol atau dijual rugi.
int? persenUntung({required int hargaJual, required int modal}) =>
    modal <= 0 || hargaJual < modal
    ? null
    : bagian(hargaJual - modal, 100, modal);
