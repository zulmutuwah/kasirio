/// Menulis uang untuk layar dan struk, misalnya `Rp 12.500`.
///
/// Jaraknya memakai spasi yang tidak bisa terpotong, supaya "Rp" dan angkanya
/// tidak terpisah baris.
String tulisRupiah(int rupiah) {
  final angka = rupiah.abs().toString();
  final hasil = StringBuffer(rupiah < 0 ? '-Rp\u00a0' : 'Rp\u00a0');
  for (var i = 0; i < angka.length; i++) {
    if (i > 0 && (angka.length - i) % 3 == 0) hasil.write('.');
    hasil.write(angka[i]);
  }
  return hasil.toString();
}
