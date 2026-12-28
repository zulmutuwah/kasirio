import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../aplikasi/minta_pin.dart';
import '../../aplikasi/penyedia_bayar.dart';
import '../../aplikasi/penyedia_kasir.dart';
import '../../data/data_kasirio.dart';
import '../../data/izin.dart';
import '../../data/setelan_kasir.dart';
import '../../data/simpanan/nomor_nota.dart';
import '../../data/simpanan/simpanan_kasir.dart';
import '../../data/simpanan/simpanan_pengaturan.dart';
import '../../data/simpanan/umum.dart';
import '../../data/tabel/staf.dart';
import '../../tampilan/tampilan.dart';

/// Pengaturan Transaksi: tampilan kasir, pengaman harga, dan nomor urut.
class LayarTransaksi extends ConsumerWidget {
  const LayarTransaksi({
    super.key,
    required this.tempat,
    required this.petugas,
  });

  final Tempat tempat;
  final Staf petugas;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final pilihan = ref.watch(penyediaPilihanKasir).value;
    if (pilihan == null) {
      return const Halaman(judul: 'Transaksi', isi: []);
    }

    Future<void> coba(Future<void> Function() tindakan) async {
      try {
        await tindakan();
      } on TidakBisaDisimpan catch (e) {
        if (context.mounted) kabari(context, e.pesan);
      } on Exception {
        if (context.mounted) kabari(context, 'Belum tersimpan. Coba lagi.');
      }
    }

    Future<void> simpan(Future<void> Function(SimpananKasir s) tindakan) =>
        coba(() => tindakan(ref.read(penyediaSimpananKasir)));

    Future<void> atur<T>(Setelan<T> setelan, T nilai, {String? disetujui}) =>
        simpan(
          (s) => s.aturPilihan(
            tempat,
            Pelaku(petugas.id, disetujuiOleh: disetujui),
            setelan,
            nilai,
          ),
        );

    Widget saklar(
      String judul,
      Setelan<bool> setelan,
      bool nyala, {
      String? keterangan,
    }) => BarisSaklar(
      judul,
      keterangan: keterangan,
      nyala: nyala,
      diubah: (v) => atur(setelan, v),
    );

    Future<void> aturPengaman(bool nyala) async {
      if (petugas.peran == Peran.pemilik) {
        return atur(SetelanKasir.pinBawahModal, nyala);
      }
      final bukti = await mintaPinPemilik(
        context,
        ref,
        tempat,
        untuk: 'mengubah pengaman harga',
      );
      if (bukti == null) return;
      await atur(SetelanKasir.pinBawahModal, nyala, disetujui: bukti.stafId);
    }

    return Halaman(
      judul: 'Transaksi',
      isi: [
        Kartu(
          judul: 'Tampilan barang di kasir',
          isi: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: Pilihan(
                daftar: {for (final t in TampilanBarang.values) t: t.nama},
                terpilih: pilihan.tampilan,
                dipilih: (t) => atur(SetelanKasir.tampilan, t),
              ),
            ),
            saklar('Letak rak', SetelanKasir.lihatRak, pilihan.lihatRak),
            saklar(
              'Diskon barang',
              SetelanKasir.lihatDiskon,
              pilihan.lihatDiskon,
              keterangan: 'Harga setelah diskon, dengan harga asalnya.',
            ),
            if (petugas.peran.bolehLihatModal)
              saklar(
                'Harga beli',
                SetelanKasir.lihatHargaBeli,
                pilihan.lihatHargaBeli,
                keterangan: 'Kasir tidak melihatnya.',
              ),
            saklar(
              'Kelompok Tersedia',
              SetelanKasir.tabTersedia,
              pilihan.tabTersedia,
              keterangan: 'Hanya barang yang stoknya masih ada.',
            ),
          ],
        ),
        Kartu(
          judul: 'Keranjang',
          isi: [
            saklar(
              'Nomor meja',
              SetelanKasir.nomorMeja,
              pilihan.nomorMeja,
              keterangan: 'Untuk warung makan dan kafe.',
            ),
            saklar(
              'Jual menurut uang pembeli',
              SetelanKasir.jualNominal,
              pilihan.jualNominal,
              keterangan:
                  'Ketik Rp 10.000, lalu jumlah barangnya dihitung sendiri.',
            ),
            if (petugas.peran.bolehLihatModal)
              saklar(
                'Perkiraan untung',
                SetelanKasir.perkiraanUntung,
                pilihan.perkiraanUntung,
                keterangan: 'Kasir tidak melihatnya.',
              ),
          ],
        ),
        Kartu(
          judul: 'Pengaman harga',
          isi: [
            BarisSaklar(
              'PIN untuk menjual di bawah harga beli',
              keterangan:
                  'Staf perlu PIN pemilik. Pemilik sendiri tidak ditanya.',
              nyala: pilihan.pinBawahModal,
              diubah: aturPengaman,
            ),
          ],
        ),
        if (ref.watch(penyediaUlangUrut).value case final ulang?)
          Kartu(
            judul: 'Nomor urut struk',
            isi: [
              Padding(
                padding: const EdgeInsets.all(16),
                child: IsianDropdown<UlangUrut>(
                  label: 'Mulai lagi dari 1',
                  contoh: 'Pilih',
                  daftar: {for (final u in UlangUrut.values) u: u.nama},
                  terpilih: ulang,
                  dipilih: (u) => atur(NomorNota.setelanUlang, u),
                ),
              ),
              _NomorBerikutnya(
                ref.watch(penyediaNomorUrut).value ?? 1,
                mulaiLagi: () => coba(
                  () => ref
                      .read(penyediaNomorNota)
                      .mulaiLagi(tempat, Pelaku(petugas.id)),
                ),
              ),
            ],
          ),
        if (pilihan.panduanDitutup)
          Tombol(
            'Tampilkan lagi panduan Langkah pertama',
            jenis: JenisTombol.garis,
            ditekan: () => simpan(
              (s) => s.aturPanduan(tempat, Pelaku(petugas.id), ditutup: false),
            ),
          ),
      ],
    );
  }
}

class _NomorBerikutnya extends StatelessWidget {
  const _NomorBerikutnya(this.nomor, {required this.mulaiLagi});

  final int nomor;
  final VoidCallback mulaiLagi;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(16, 8, 8, 8),
    child: Row(
      children: [
        Expanded(
          child: Text('Nota berikutnya nomor $nomor', style: Huruf.baris),
        ),
        if (nomor > 1)
          Tombol(
            'Mulai dari 1',
            jenis: JenisTombol.tautan,
            penuh: false,
            ditekan: mulaiLagi,
          ),
      ],
    ),
  );
}
