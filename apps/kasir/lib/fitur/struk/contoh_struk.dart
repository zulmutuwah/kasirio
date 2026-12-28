import '../../data/data_kasirio.dart';
import '../../data/simpanan/pembaca_nota.dart';
import '../../data/tabel/nota.dart';
import '../../data/tabel/pembayaran.dart';

/// Nota karangan untuk contoh di pengaturan struk. Isinya dipilih supaya
/// setiap saklar terlihat pengaruhnya.
NotaLengkap contohNota() {
  final waktu = DateTime(2026, 1, 5, 10, 30);
  NotaBaris baris(
    int urutan,
    String nama,
    String satuan,
    int jumlah,
    int harga,
    int subtotal,
  ) => NotaBaris(
    id: '',
    dibuatPada: waktu,
    usahaId: '',
    tokoId: '',
    notaId: '',
    urutan: urutan,
    nama: nama,
    satuan: satuan,
    isi: 1000,
    stokDihitung: true,
    jumlah: jumlah,
    harga: harga,
    diskon: 0,
    subtotal: subtotal,
  );
  return NotaLengkap(
    kasir: 'Nama kasir',
    nota: Nota(
      id: '',
      dibuatPada: waktu,
      usahaId: '',
      tokoId: '',
      perangkatId: '',
      nomor: 'TRX-20260105-A1-0012',
      nomorUrut: 12,
      jenis: JenisNota.jual,
      waktu: waktu,
      stafId: '',
      namaPelanggan: 'Nama pelanggan',
      subtotal: 50000,
      diskon: 0,
      layananPersen: 0,
      layanan: 0,
      namaPajak: 'Pajak',
      pajakPersen: 1000,
      pajak: 5000,
      biayaLain: 0,
      pembulatan: 0,
      total: 55000,
      untung: 0,
      mdr: 0,
    ),
    baris: [
      BarisNota(baris(1, 'Teh Botol', 'Botol', 2000, 5000, 10000), const []),
      BarisNota(baris(2, 'Beras 2 kg', 'Karung', 1000, 40000, 40000), const []),
    ],
    bayar: [
      for (final (i, (jenis, nama, jumlah)) in const [
        (JenisBayar.tunai, 'Tunai', 25000),
        (JenisBayar.kasbon, 'Kasbon', 30000),
      ].indexed)
        NotaBayar(
          id: '',
          dibuatPada: waktu,
          usahaId: '',
          tokoId: '',
          notaId: '',
          urutan: i + 1,
          jenis: jenis,
          nama: nama,
          jumlah: jumlah,
          mdr: 0,
        ),
    ],
    biaya: const [],
    pelanggan: Pelanggan(
      id: '',
      dibuatPada: waktu,
      diubahPada: waktu,
      usahaId: '',
      nama: 'Nama pelanggan',
      alamat: 'Alamat pelanggan',
    ),
    jatuhTempo: DateTime(2026, 1, 12),
  );
}
