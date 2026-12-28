import 'bulat.dart';
import 'jumlah.dart';

enum MetodeModal { hargaTerakhir, fifo, lifo, rataRata }

/// Satu kali barang masuk yang mungkin masih tersisa.
class Lapisan {
  const Lapisan({required this.id, required this.sisa, required this.nilai});

  final String id;
  final Jumlah sisa;

  /// Nilai semua [sisa] dalam rupiah, bukan modal per satuan. Dengan begitu
  /// nilainya tidak pernah bergeser karena pembulatan.
  final int nilai;
}

/// Stok satu barang di satu toko.
///
/// [lapisan] urut dari yang paling lama masuk. Lapisan yang habis boleh ikut,
/// dan harus ikut kalau barangnya mau dikembalikan ke sana.
class StokBarang {
  const StokBarang({this.lapisan = const [], this.minus = Jumlah.nol});

  final List<Lapisan> lapisan;

  /// Yang sudah terjual tetapi belum ada barangnya.
  final Jumlah minus;

  /// Stok per seribu. Bisa minus.
  int get stok => _semua(lapisan) - minus.perseribu;
}

/// Bagian modal satu baris nota yang berasal dari satu lapisan.
class BagianModal {
  const BagianModal({
    required this.lapisanId,
    required this.jumlah,
    required this.nilai,
  });

  /// Kosong kalau terjual saat stok minus, atau stoknya tidak dihitung.
  final String? lapisanId;
  final Jumlah jumlah;

  /// Modal semua [jumlah] dalam rupiah.
  final int nilai;
}

class HasilKeluar {
  const HasilKeluar._(this.stok, this.modal);

  final StokBarang stok;

  /// Disimpan di nota, urut menurut keluarnya. Dipakai lagi saat retur.
  final List<BagianModal> modal;

  int get nilai => jumlahModal(modal);
}

class HasilMasuk {
  const HasilMasuk._(this.stok, this.nilaiPenutup);

  final StokBarang stok;

  /// Nilai barang yang dipakai menutup stok minus, jadi tidak masuk lapisan.
  final int nilaiPenutup;
}

int jumlahModal(Iterable<BagianModal> modal) =>
    modal.fold(0, (total, m) => total + m.nilai);

/// Modal barang yang stoknya tidak dihitung, jasa, atau tambahan. Selalu
/// memakai harga beli di data barang.
BagianModal modalTanpaStok({required Jumlah jumlah, required int hargaBeli}) =>
    BagianModal(lapisanId: null, jumlah: jumlah, nilai: jumlah.kali(hargaBeli));

/// Barang masuk membuat lapisan baru [id] di urutan paling akhir. Stok minus
/// ditutup dulu, jadi isi lapisannya bisa kurang dari [jumlah], bahkan nol.
HasilMasuk barangMasuk(
  StokBarang stok, {
  required String id,
  required Jumlah jumlah,
  required int hargaBeli,
}) {
  if (stok.lapisan.any((l) => l.id == id)) {
    throw ArgumentError.value(id, 'id', 'lapisan sudah ada');
  }
  return _masuk(stok, id, jumlah, jumlah.kali(hargaBeli));
}

/// Mengeluarkan barang dan mencari modalnya menurut [metode].
///
/// Tidak pernah menolak. Kekurangannya menjadi stok minus dan memakai
/// [hargaBeli], yaitu harga beli di data barang.
HasilKeluar barangKeluar(
  StokBarang stok, {
  required MetodeModal metode,
  required Jumlah jumlah,
  required int hargaBeli,
}) {
  final ada = Jumlah(_semua(stok.lapisan));
  final dariLapisan = jumlah.palingBanyak(ada);
  final kurang = jumlah - dariLapisan;

  final sisa = [...stok.lapisan];
  final modal = <BagianModal>[];
  final urutan = metode == MetodeModal.lifo
      ? [for (var i = sisa.length - 1; i >= 0; i--) i]
      : [for (var i = 0; i < sisa.length; i++) i];
  var perlu = dariLapisan;
  for (final i in urutan) {
    final lama = sisa[i];
    final ambil = perlu.palingBanyak(lama.sisa);
    if (ambil == Jumlah.nol) continue;
    final nilai = bagian(lama.nilai, ambil.perseribu, lama.sisa.perseribu);
    modal.add(BagianModal(lapisanId: lama.id, jumlah: ambil, nilai: nilai));
    sisa[i] = Lapisan(
      id: lama.id,
      sisa: lama.sisa - ambil,
      nilai: lama.nilai - nilai,
    );
    perlu = perlu - ambil;
  }

  final modalAkhir = switch (metode) {
    MetodeModal.fifo || MetodeModal.lifo => modal,
    MetodeModal.hargaTerakhir => _nilaiBaru(
      modal,
      // Selisih nilai stok sebelum dan sesudah, supaya penjualan pecahan
      // yang berulang tidak menumpuk pembulatan.
      ada.kali(hargaBeli) - (ada - dariLapisan).kali(hargaBeli),
    ),
    MetodeModal.rataRata => _nilaiBaru(
      modal,
      bagian(_nilai(stok.lapisan), dariLapisan.perseribu, ada.perseribu),
    ),
  };
  if (metode == MetodeModal.rataRata) {
    final nilai = sebar(_nilai(stok.lapisan) - jumlahModal(modalAkhir), [
      for (final l in sisa) l.sisa.perseribu,
    ]);
    for (var i = 0; i < sisa.length; i++) {
      sisa[i] = Lapisan(id: sisa[i].id, sisa: sisa[i].sisa, nilai: nilai[i]);
    }
  }

  return HasilKeluar._(StokBarang(lapisan: sisa, minus: stok.minus + kurang), [
    ...modalAkhir,
    if (kurang > Jumlah.nol)
      modalTanpaStok(jumlah: kurang, hargaBeli: hargaBeli),
  ]);
}

/// Memilih modal yang kembali dari satu baris nota. Yang terakhir keluar
/// kembali lebih dulu.
///
/// [sudahKembali] adalah jumlah dari baris ini di semua retur sebelumnya.
List<BagianModal> modalKembali(
  List<BagianModal> modal, {
  required Jumlah sudahKembali,
  required Jumlah kembali,
}) {
  final hasil = <BagianModal>[];
  var lewati = sudahKembali;
  var perlu = kembali;
  for (final m in modal.reversed) {
    final dilewati = lewati.palingBanyak(m.jumlah);
    lewati = lewati - dilewati;
    final ambil = perlu.palingBanyak(m.jumlah - dilewati);
    if (ambil == Jumlah.nol) continue;
    perlu = perlu - ambil;
    int sampai(Jumlah j) => bagian(m.nilai, j.perseribu, m.jumlah.perseribu);
    hasil.add(
      BagianModal(
        lapisanId: m.lapisanId,
        jumlah: ambil,
        nilai: sampai(dilewati + ambil) - sampai(dilewati),
      ),
    );
  }
  if (perlu > Jumlah.nol) {
    throw ArgumentError.value(kembali, 'kembali', 'melebihi yang terjual');
  }
  return hasil;
}

/// Mengembalikan [modal] dari [modalKembali] ke lapisan asalnya. Stok minus
/// ditutup dulu.
///
/// Bagian tanpa lapisan masuk sebagai lapisan baru [idLapisanBaru]. Untuk
/// barang yang stoknya tidak dihitung, fungsi ini tidak perlu dipanggil.
HasilMasuk barangKembali(
  StokBarang stok, {
  required List<BagianModal> modal,
  required String idLapisanBaru,
}) {
  var hasil = stok;
  var penutup = 0;
  for (final m in modal) {
    if (m.lapisanId != null && !hasil.lapisan.any((l) => l.id == m.lapisanId)) {
      throw ArgumentError.value(m.lapisanId, 'modal', 'lapisan tidak ada');
    }
    final satu = _masuk(
      hasil,
      m.lapisanId ?? idLapisanBaru,
      m.jumlah,
      m.nilai,
      buatKosong: false,
    );
    hasil = satu.stok;
    penutup += satu.nilaiPenutup;
  }
  return HasilMasuk._(hasil, penutup);
}

/// Nilai stok menurut metode toko. Stok minus tidak punya nilai.
int nilaiStok(
  StokBarang stok, {
  required MetodeModal metode,
  required int hargaBeli,
}) => metode == MetodeModal.hargaTerakhir
    ? Jumlah(_semua(stok.lapisan)).kali(hargaBeli)
    : _nilai(stok.lapisan);

/// Modal satu satuan untuk penjualan berikutnya, hanya untuk ditampilkan. Yang
/// disimpan di nota selalu hasil [barangKeluar].
int modalSatuan(
  StokBarang stok, {
  required MetodeModal metode,
  required int hargaBeli,
}) {
  if (metode == MetodeModal.hargaTerakhir) return hargaBeli;
  final ada = stok.lapisan.where((l) => l.sisa > Jumlah.nol);
  if (ada.isEmpty) return hargaBeli;
  return switch (metode) {
    MetodeModal.fifo => _perSatuan(ada.first.nilai, ada.first.sisa.perseribu),
    MetodeModal.lifo => _perSatuan(ada.last.nilai, ada.last.sisa.perseribu),
    _ => _perSatuan(_nilai(stok.lapisan), _semua(stok.lapisan)),
  };
}

/// Membetulkan harga beli lapisan [id]. Hanya mengenai yang belum terjual.
///
/// Dengan rata-rata, selisihnya dibagi ke semua lapisan. Nilai stok paling
/// sedikit nol.
StokBarang perbaikiHargaBeli(
  StokBarang stok, {
  required String id,
  required MetodeModal metode,
  required int hargaLama,
  required int hargaBaru,
}) {
  final i = stok.lapisan.indexWhere((l) => l.id == id);
  if (i < 0) throw ArgumentError.value(id, 'id', 'lapisan tidak ada');
  final sisa = stok.lapisan[i].sisa;
  final List<int> nilai;
  if (metode == MetodeModal.rataRata) {
    final semua =
        _nilai(stok.lapisan) + sisa.kali(hargaBaru) - sisa.kali(hargaLama);
    nilai = sebar(semua < 0 ? 0 : semua, [
      for (final l in stok.lapisan) l.sisa.perseribu,
    ]);
  } else {
    nilai = [for (final l in stok.lapisan) l.nilai];
    nilai[i] = sisa.kali(hargaBaru);
  }
  return StokBarang(
    lapisan: [
      for (final (j, l) in stok.lapisan.indexed)
        Lapisan(id: l.id, sisa: l.sisa, nilai: nilai[j]),
    ],
    minus: stok.minus,
  );
}

int _perSatuan(int nilai, int perseribu) => bagian(nilai, 1000, perseribu);

HasilMasuk _masuk(
  StokBarang stok,
  String id,
  Jumlah jumlah,
  int nilai, {
  bool buatKosong = true,
}) {
  final menutup = jumlah.palingBanyak(stok.minus);
  final nilaiPenutup = bagian(nilai, menutup.perseribu, jumlah.perseribu);
  final isi = jumlah - menutup;
  final lapisan = [...stok.lapisan];
  final i = lapisan.indexWhere((l) => l.id == id);
  if (i >= 0) {
    lapisan[i] = Lapisan(
      id: id,
      sisa: lapisan[i].sisa + isi,
      nilai: lapisan[i].nilai + nilai - nilaiPenutup,
    );
  } else if (buatKosong || isi > Jumlah.nol) {
    lapisan.add(Lapisan(id: id, sisa: isi, nilai: nilai - nilaiPenutup));
  }
  return HasilMasuk._(
    StokBarang(lapisan: lapisan, minus: stok.minus - menutup),
    nilaiPenutup,
  );
}

List<BagianModal> _nilaiBaru(List<BagianModal> modal, int nilai) {
  final baru = sebar(nilai, [for (final m in modal) m.jumlah.perseribu]);
  return [
    for (final (i, m) in modal.indexed)
      BagianModal(lapisanId: m.lapisanId, jumlah: m.jumlah, nilai: baru[i]),
  ];
}

int _semua(List<Lapisan> lapisan) =>
    lapisan.fold(0, (total, l) => total + l.sisa.perseribu);

int _nilai(List<Lapisan> lapisan) =>
    lapisan.fold(0, (total, l) => total + l.nilai);
