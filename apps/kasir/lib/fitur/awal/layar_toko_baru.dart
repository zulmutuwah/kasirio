import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../aplikasi/penyedia.dart';
import '../../data/tabel/usaha.dart';
import '../../tampilan/tampilan.dart';

/// Membuat toko di perangkat baru. Yang wajib hanya nama toko.
class LayarTokoBaru extends ConsumerStatefulWidget {
  const LayarTokoBaru({super.key, required this.dibuat, this.kembali});

  /// Dipanggil setelah toko tersimpan.
  final VoidCallback dibuat;
  final VoidCallback? kembali;

  @override
  ConsumerState<LayarTokoBaru> createState() => _LayarTokoBaruState();
}

class _LayarTokoBaruState extends ConsumerState<LayarTokoBaru> {
  final _nama = TextEditingController();
  final _telepon = TextEditingController();
  final _alamat = TextEditingController();
  JenisUsaha? _jenis;
  bool _lengkap = false;
  bool _menyimpan = false;
  String? _salahNama;
  String? _gagal;

  @override
  void dispose() {
    _nama.dispose();
    _telepon.dispose();
    _alamat.dispose();
    super.dispose();
  }

  Future<void> _simpan() async {
    if (_menyimpan) return;
    if (_nama.text.trim().isEmpty) {
      setState(
        () => _salahNama = 'Isi nama toko dulu. Nama ini tampil di struk.',
      );
      return;
    }
    setState(() {
      _menyimpan = true;
      _gagal = null;
    });
    try {
      await ref
          .read(penyediaSimpananToko)
          .buat(
            nama: _nama.text,
            jenis: _jenis,
            telepon: _telepon.text,
            alamat: _alamat.text,
          );
    } on Exception {
      if (!mounted) return;
      setState(() {
        _menyimpan = false;
        _gagal = 'Toko belum tersimpan. Coba lagi.';
      });
      return;
    }
    if (mounted) widget.dibuat();
  }

  @override
  Widget build(BuildContext context) {
    return LayarSatuTugas(
      kembali: _menyimpan ? null : widget.kembali,
      judul: 'Toko baru',
      penjelasan: 'Cukup nama toko. Yang lain bisa diisi nanti di Pengaturan.',
      isi: [
        Isian(
          label: 'Nama toko',
          contoh: 'Contoh: Toko Kenanga',
          pengendali: _nama,
          salah: _salahNama,
          besarkanKata: true,
          berubah: (_) {
            if (_salahNama != null) setState(() => _salahNama = null);
          },
          selesai: (_) => _simpan(),
        ),
        IsianDropdown<JenisUsaha?>(
          label: 'Jenis usaha (boleh dilewati)',
          contoh: 'Pilih jenis usaha',
          daftar: {
            for (final j in JenisUsaha.values) j: j.nama,
            null: 'Lewati dulu',
          },
          terpilih: _jenis,
          dipilih: (j) => setState(() => _jenis = j),
        ),
        if (_lengkap) ...[
          Isian(
            label: 'Nomor HP toko (boleh kosong)',
            contoh: '0812-0000-0000',
            pengendali: _telepon,
            papanKetik: TextInputType.phone,
            penyaring: [
              FilteringTextInputFormatter.allow(RegExp('[0-9+ -]')),
              LengthLimitingTextInputFormatter(20),
            ],
          ),
          Isian(
            label: 'Alamat (boleh kosong)',
            contoh: 'Tampil di struk',
            pengendali: _alamat,
            besarkanKata: true,
          ),
        ] else
          Tombol(
            'Tambah nomor HP dan alamat',
            jenis: JenisTombol.tautan,
            ditekan: () => setState(() => _lengkap = true),
          ),
        if (_gagal != null) Pesan(_gagal!),
        Tombol(
          _menyimpan ? 'Menyimpan...' : 'Lanjut',
          ditekan: _menyimpan ? null : _simpan,
        ),
      ],
    );
  }
}
