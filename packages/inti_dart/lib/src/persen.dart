/// Persen yang disimpan sebagai bilangan bulat perseratus persen,
/// misalnya 11% = 1100 dan 0,7% = 70. Tidak memakai pecahan supaya hasilnya
/// sama persis di Dart dan TypeScript.
extension type const Persen._(int perseratus) {
  factory Persen(int perseratus) {
    if (perseratus < 0) {
      throw ArgumentError.value(perseratus, 'perseratus', 'tidak boleh minus');
    }
    return Persen._(perseratus);
  }

  static const nol = Persen._(0);

  /// Bagian persen ini dari [rupiah], dibulatkan ke rupiah terdekat.
  /// Pecahan tepat setengah dibulatkan ke atas.
  int dari(int rupiah) {
    if (rupiah < 0) {
      throw ArgumentError.value(rupiah, 'rupiah', 'tidak boleh minus');
    }
    return (rupiah * perseratus + 5000) ~/ 10000;
  }
}
