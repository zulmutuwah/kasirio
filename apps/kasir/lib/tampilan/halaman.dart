import 'package:material_ui/material_ui.dart';

/// Lebar terbesar isi halaman, supaya kalimatnya tetap enak dibaca di layar
/// lebar.
const lebarHalaman = 720.0;

/// Kerangka halaman biasa: judul di atas, isi di bawahnya yang bisa digeser.
class Halaman extends StatelessWidget {
  const Halaman({
    super.key,
    required this.judul,
    required this.isi,
    this.menu,
    this.bawah,
  });

  final String judul;
  final List<Widget> isi;

  /// Menu samping. Kosong berarti tombol kembali yang tampil.
  final Widget? menu;

  /// Tombol utama yang selalu terlihat di bawah.
  final Widget? bawah;

  @override
  Widget build(BuildContext context) => KerangkaHalaman(
    judul: judul,
    menu: menu,
    bawah: bawah,
    isi: SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: _tengah(
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 14,
          children: isi,
        ),
      ),
    ),
  );
}

Widget _tengah(Widget anak) => Center(
  heightFactor: 1,
  child: ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: lebarHalaman),
    child: anak,
  ),
);

/// Bilah judul dan tombol bawah. Isinya mengatur gesernya sendiri. Dipakai
/// oleh [Halaman] dan `HalamanDaftar`.
class KerangkaHalaman extends StatelessWidget {
  const KerangkaHalaman({
    super.key,
    required this.judul,
    required this.isi,
    this.menu,
    this.bawah,
  });

  final String judul;
  final Widget isi;
  final Widget? menu;
  final Widget? bawah;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(judul)),
      drawer: menu,
      // Di sini, supaya kabar singkat muncul di atas tombolnya, bukan
      // menutupinya.
      bottomNavigationBar: bawah == null
          ? null
          : SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                child: _tengah(bawah!),
              ),
            ),
      body: SafeArea(child: isi),
    );
  }
}
