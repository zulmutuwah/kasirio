import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../aplikasi/penyedia.dart';
import '../../data/data_kasirio.dart';
import '../../data/izin.dart';
import '../../data/simpanan/umum.dart';
import '../../data/tabel/staf.dart';
import '../../tampilan/tampilan.dart';

/// Lupa PIN pemilik. PIN belum bisa dibuat ulang sebelum ada akun, jadi layar
/// ini menunjukkan cara tetap jualan.
///
/// Ditutup dengan `true` kalau pemakai mau memilih orang lain.
class LayarLupaPin extends ConsumerStatefulWidget {
  const LayarLupaPin({super.key, required this.tempat});

  final Tempat tempat;

  @override
  ConsumerState<LayarLupaPin> createState() => _LayarLupaPinState();
}

class _LayarLupaPinState extends ConsumerState<LayarLupaPin> {
  bool _membuat = false;
  String? _gagal;

  void _tutup({bool pilihOrang = false}) =>
      Navigator.of(context).pop(pilihOrang);

  Future<void> _jualan() async {
    if (_membuat) return;
    setState(() {
      _membuat = true;
      _gagal = null;
    });
    // Halaman ini ditutup sendiri begitu ada yang bertugas.
    final induk = Navigator.of(context).context;
    try {
      final nama = await ref
          .read(penyediaSimpananSesi)
          .jualanSebagaiKasir(widget.tempat);
      if (induk.mounted) {
        kabari(induk, 'Sekarang $nama yang bertugas. Ini tercatat.');
      }
    } on Exception catch (e) {
      if (!mounted) return;
      setState(() {
        _membuat = false;
        _gagal = switch (e) {
          TidakBisaDisimpan(:final pesan) => pesan,
          _ => 'Belum bisa. Coba lagi.',
        };
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final petugas = ref.watch(penyediaPetugas);
    final staf = ref.watch(penyediaDaftarStaf);
    final siap = petugas.hasValue && staf.hasValue;
    final bertugas = petugas.value;
    final pengganti = [
      for (final s in staf.value ?? const <Staf>[])
        if (s.bisaGantikanJualan) s.nama,
    ];
    return LayarSatuTugas(
      kembali: _tutup,
      judul: 'Lupa PIN pemilik',
      penjelasan:
          'PIN belum bisa dibuat ulang. Coba ingat lagi, PIN Anda 4 sampai 6 '
          'angka.',
      isi: [
        if (staf.hasError || petugas.hasError)
          Pesan(
            'Daftar staf belum bisa dibaca. Datanya tidak diubah.',
            tindakan: 'Coba lagi',
            ditekan: () => ref
              ..invalidate(penyediaDaftarStaf)
              ..invalidate(penyediaPetugas),
          )
        else if (siap)
          ...switch (bertugas?.peran) {
            Peran.pemilik => _pemilikMasuk(),
            null when pengganti.isEmpty => _tanpaStaf(),
            null => _adaStaf(pengganti),
            _ => _stafMasuk(bertugas!.nama),
          },
        if (_gagal != null) Pesan(_gagal!),
      ],
    );
  }

  List<Widget> _pemilikMasuk() => [
    const Pesan(
      'Jualan tetap bisa. Anda masih masuk di perangkat ini.',
      jenis: JenisPesan.berhasil,
    ),
    const Pesan(
      'Jangan ganti kasir dulu. Setelah terkunci, Anda butuh PIN untuk masuk '
      'lagi.',
      jenis: JenisPesan.peringatan,
    ),
    const _TetapButuhPin([
      'Simpan cadangan',
      'Ganti metode modal',
      'Ubah harga beli stok',
      'Ganti PIN',
    ]),
    Tombol('Kembali', ditekan: _tutup),
  ];

  List<Widget> _stafMasuk(String nama) => [
    Pesan(
      'Jualan tetap jalan. $nama masih bertugas.',
      jenis: JenisPesan.berhasil,
    ),
    const _TetapButuhPin(_untukStaf),
    Tombol('Kembali', ditekan: _tutup),
  ];

  List<Widget> _adaStaf(List<String> nama) => [
    Pesan(
      'Jualan tetap jalan. '
      '${nama.length > 2 ? '${nama.length} staf' : nama.join(' dan ')} tetap '
      'bisa masuk dan melayani pembeli.',
      jenis: JenisPesan.berhasil,
    ),
    const _TetapButuhPin(_untukStaf),
    Tombol(
      'Pilih siapa yang bertugas',
      ditekan: () => _tutup(pilihOrang: true),
    ),
    Tombol('Coba PIN lagi', jenis: JenisTombol.sekunder, ditekan: _tutup),
  ];

  List<Widget> _tanpaStaf() => [
    const Pesan(
      'Jualan tetap bisa. Aplikasi membuat staf bernama Kasir, tanpa PIN, '
      'yang hanya bisa jualan.',
      jenis: JenisPesan.berhasil,
    ),
    const _TetapButuhPin([
      'Batal nota dan retur',
      'Laporan',
      'Simpan cadangan',
      'Staf dan pengaturan toko',
    ]),
    Tombol(
      _membuat ? 'Menyiapkan...' : 'Jualan sebagai kasir',
      ditekan: _membuat ? null : _jualan,
    ),
    Tombol(
      'Coba PIN lagi',
      jenis: JenisTombol.sekunder,
      ditekan: _membuat ? null : _tutup,
    ),
  ];

  static const _untukStaf = [
    'Batal nota dan retur',
    'Simpan cadangan',
    'Tambah dan ubah staf',
  ];
}

class _TetapButuhPin extends StatelessWidget {
  const _TetapButuhPin(this.daftar);

  final List<String> daftar;

  @override
  Widget build(BuildContext context) => Kartu(
    judul: 'Tetap butuh PIN pemilik',
    isi: [for (final d in daftar) Baris(d)],
  );
}
