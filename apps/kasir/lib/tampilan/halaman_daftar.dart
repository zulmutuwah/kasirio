import 'package:material_ui/material_ui.dart';

import 'halaman.dart';
import 'tema.dart';
import 'warna.dart';

/// Halaman dengan daftar panjang. Hanya baris yang terlihat yang dibuat, jadi
/// ribuan baris tetap ringan. Daftar pendek cukup memakai `Halaman`.
class HalamanDaftar extends StatelessWidget {
  const HalamanDaftar({
    super.key,
    required this.judul,
    required this.atas,
    required this.banyak,
    required this.baris,
    this.sampaiBawah,
    this.menu,
    this.bawah,
  });

  final String judul;

  /// Di atas daftarnya, ikut tergeser. Misalnya pencarian dan saringan.
  final List<Widget> atas;
  final int banyak;
  final IndexedWidgetBuilder baris;

  /// Dipanggil saat hampir sampai baris terakhir, untuk memuat sambungannya.
  final VoidCallback? sampaiBawah;
  final Widget? menu;
  final Widget? bawah;

  bool _digeser(ScrollNotification kabar) {
    if (kabar.metrics.axis == Axis.vertical &&
        kabar.metrics.extentAfter < 600) {
      sampaiBawah?.call();
    }
    return false;
  }

  @override
  Widget build(BuildContext context) => KerangkaHalaman(
    judul: judul,
    menu: menu,
    bawah: bawah,
    isi: LayoutBuilder(
      builder: (context, batas) {
        final sisi = batas.maxWidth > lebarHalaman + 32
            ? (batas.maxWidth - lebarHalaman) / 2
            : 16.0;
        return NotificationListener<ScrollNotification>(
          onNotification: _digeser,
          child: CustomScrollView(
            slivers: [
              SliverPadding(
                padding: EdgeInsets.fromLTRB(sisi, 16, sisi, 14),
                sliver: SliverToBoxAdapter(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: 14,
                    children: atas,
                  ),
                ),
              ),
              if (banyak > 0)
                SliverPadding(
                  padding: EdgeInsets.fromLTRB(sisi, 0, sisi, 16),
                  sliver: DecoratedSliver(
                    decoration: BoxDecoration(
                      color: Warna.permukaan,
                      borderRadius: sudutKartu,
                      border: Border.all(color: Warna.garis),
                    ),
                    sliver: SliverPadding(
                      padding: const EdgeInsets.all(1),
                      sliver: SliverList.separated(
                        itemCount: banyak,
                        separatorBuilder: (_, _) => const Divider(),
                        itemBuilder: (context, i) => Material(
                          color: Colors.transparent,
                          borderRadius: BorderRadius.vertical(
                            top: Radius.circular(i == 0 ? 9 : 0),
                            bottom: Radius.circular(i == banyak - 1 ? 9 : 0),
                          ),
                          clipBehavior: i == 0 || i == banyak - 1
                              ? Clip.antiAlias
                              : Clip.none,
                          child: baris(context, i),
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    ),
  );
}
