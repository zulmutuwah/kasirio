/// Satu baris cetakan. Panjangnya sudah pas dengan lebar kertas.
class BarisCetak {
  const BarisCetak(this.teks, {this.tebal = false});

  final String teks;
  final bool tebal;

  @override
  bool operator ==(Object other) =>
      other is BarisCetak && other.teks == teks && other.tebal == tebal;

  @override
  int get hashCode => Object.hash(teks, tebal);

  @override
  String toString() => tebal ? '*$teks' : teks;
}

const _setara = {
  '\u00a0': ' ',
  '\t': ' ',
  '\n': ' ',
  '×': 'x',
  '–': '-',
  '—': '-',
  '•': '-',
  '…': '...',
  '‘': "'",
  '’': "'",
  '“': '"',
  '”': '"',
  '½': '1/2',
  '¼': '1/4',
  '¾': '3/4',
};
const _berhias = 'àáâãäåçèéêëìíîïñòóôõöùúûüýÀÁÂÃÄÅÇÈÉÊËÌÍÎÏÑÒÓÔÕÖÙÚÛÜÝ';
const _polos = 'aaaaaaceeeeiiiinooooouuuuyAAAAAACEEEEIIIINOOOOOUUUUY';

/// Hanya huruf yang dikenal semua printer struk. Yang lain diganti yang
/// setara, atau "?". Kode kendali dibuang, supaya nama barang tidak bisa
/// menjadi perintah printer.
String hurufPrinter(String teks) {
  final hasil = StringBuffer();
  for (final kode in teks.runes) {
    final huruf = String.fromCharCode(kode);
    if (_setara[huruf] case final ganti?) {
      hasil.write(ganti);
    } else if (kode >= 0x20 && kode < 0x7f) {
      hasil.write(huruf);
    } else if (_berhias.indexOf(huruf) case final i when i >= 0) {
      hasil.write(_polos[i]);
    } else if (kode >= 0xa0 && kode != 0x200d && kode != 0xfe0f) {
      hasil.write('?');
    }
  }
  return hasil.toString();
}

const _esc = 0x1b;
const _gs = 0x1d;

/// Menanyakan sensor kertas. Dijawab satu byte oleh printer yang mendukung.
const tanyaKertas = [0x10, 0x04, 0x04];

/// Jawaban [tanyaKertas]. Kosong kalau byte itu bukan jawaban yang sah.
bool? kertasHabis(int jawaban) =>
    jawaban & 0x93 != 0x12 ? null : jawaban & 0x60 != 0;

/// Perintah ESC/POS untuk mencetak [baris] sebanyak [lembar].
List<int> perintahCetak(
  List<BarisCetak> baris, {
  int lembar = 1,
  int barisKosong = 2,
  bool potong = false,
}) => [
  for (var i = 0; i < lembar; i++) ...[
    _esc, 0x40, // mulai dari keadaan awal
    for (final b in baris) ...[
      if (b.tebal) ...[_esc, 0x45, 1],
      ...hurufPrinter(b.teks).codeUnits,
      0x0a,
      if (b.tebal) ...[_esc, 0x45, 0],
    ],
    if (barisKosong > 0) ...[_esc, 0x64, barisKosong],
    if (potong) ...[_gs, 0x56, 0x42, 0],
  ],
];
