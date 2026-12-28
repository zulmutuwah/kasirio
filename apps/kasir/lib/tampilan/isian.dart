import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'tema.dart';
import 'tombol.dart';
import 'warna.dart';

/// Isian dengan nama di atasnya dan pesan salah di bawahnya.
class Isian extends StatefulWidget {
  const Isian({
    super.key,
    required this.label,
    this.pengendali,
    this.contoh,
    this.keterangan,
    this.salah,
    this.awalan,
    this.akhiran,
    this.rahasia = false,
    this.kode = false,
    this.besarkanKata = false,
    this.langsungIsi = false,
    this.papanKetik,
    this.penyaring,
    this.berubah,
    this.selesai,
    this.fokus,
    this.ditekan,
  });

  final String label;
  final TextEditingController? pengendali;
  final String? contoh;
  final String? keterangan;

  /// Apa yang salah dan cara memperbaikinya. Menggantikan [keterangan].
  final String? salah;

  /// Tulisan tetap di depan dan di belakang isian, misalnya "Rp" dan "Pcs".
  final String? awalan;
  final String? akhiran;

  /// Tulisannya disembunyikan, dengan tombol Lihat.
  final bool rahasia;

  /// Isian kode, misalnya kode pemulihan: hurufnya besar dan di tengah.
  final bool kode;

  /// Papan ketik memulai setiap kata dengan huruf besar, untuk nama.
  final bool besarkanKata;

  /// Papan ketik langsung terbuka. Hanya untuk isian utama di dialog.
  final bool langsungIsi;
  final TextInputType? papanKetik;
  final List<TextInputFormatter>? penyaring;
  final ValueChanged<String>? berubah;
  final ValueChanged<String>? selesai;
  final FocusNode? fokus;
  final VoidCallback? ditekan;

  @override
  State<Isian> createState() => _IsianState();
}

class _IsianState extends State<Isian> {
  bool _lihat = false;

  @override
  Widget build(BuildContext context) {
    final salah = widget.salah;
    OutlineInputBorder garis(Color warna, double tebal) => OutlineInputBorder(
      borderRadius: sudutTombol,
      borderSide: BorderSide(color: warna, width: tebal),
      gapPadding: 0,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ExcludeSemantics(child: Text(widget.label, style: Huruf.label)),
        const SizedBox(height: 6),
        Semantics(
          label: widget.label,
          child: TextField(
            controller: widget.pengendali,
            focusNode: widget.fokus,
            onTap: widget.ditekan,
            autofocus: widget.langsungIsi,
            style: widget.kode ? Huruf.isianKode : Huruf.isian,
            textAlign: widget.kode ? TextAlign.center : TextAlign.start,
            textCapitalization: widget.kode
                ? TextCapitalization.characters
                : widget.besarkanKata
                ? TextCapitalization.words
                : TextCapitalization.none,
            autocorrect: !widget.kode,
            enableSuggestions: !widget.kode,
            obscureText: widget.rahasia && !_lihat,
            keyboardType: widget.papanKetik,
            inputFormatters: widget.penyaring,
            onChanged: widget.berubah,
            onSubmitted: widget.selesai,
            decoration: InputDecoration(
              // Awalan dan akhiran tampil juga selama isiannya kosong.
              floatingLabelBehavior: FloatingLabelBehavior.always,
              prefixText: widget.awalan == null ? null : '${widget.awalan} ',
              prefixStyle: Huruf.isian.copyWith(color: Warna.teksKedua),
              suffixText: widget.akhiran,
              suffixStyle: Huruf.isian.copyWith(color: Warna.teksKedua),
              hintText: widget.contoh,
              hintStyle: (widget.kode ? Huruf.isianKode : Huruf.isian).copyWith(
                color: Warna.teksPudar,
              ),
              filled: true,
              fillColor: Warna.permukaan,
              constraints: const BoxConstraints(minHeight: 48),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 14,
                vertical: 13,
              ),
              enabledBorder: salah == null
                  ? garis(Warna.garisIsian, 1)
                  : garis(Warna.bahaya, 2),
              focusedBorder: garis(
                salah == null ? Warna.utama : Warna.bahaya,
                2,
              ),
              suffixIcon: widget.rahasia
                  ? Tombol(
                      _lihat ? 'Tutup' : 'Lihat',
                      jenis: JenisTombol.tautan,
                      penuh: false,
                      ditekan: () => setState(() => _lihat = !_lihat),
                    )
                  : null,
            ),
          ),
        ),
        if (salah != null) ...[
          const SizedBox(height: 6),
          Semantics(
            liveRegion: true,
            child: Text(
              salah,
              style: Huruf.label.copyWith(fontSize: 13, color: Warna.bahaya),
            ),
          ),
        ] else if (widget.keterangan != null) ...[
          const SizedBox(height: 6),
          Text(widget.keterangan!, style: Huruf.keterangan),
        ],
      ],
    );
  }
}
