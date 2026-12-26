import 'dart:async';

import 'package:flutter/widgets.dart';

/// Hitung mundur setelah terlalu banyak salah mengisi PIN atau kode.
mixin TungguCoba<T extends StatefulWidget> on State<T> {
  Timer? _detak;
  int _detik = 0;

  /// Nol kalau boleh mencoba lagi.
  int get detikTunggu => _detik;

  void mulaiTunggu(Duration sisa) {
    _detak?.cancel();
    setState(() => _detik = (sisa.inMilliseconds / 1000).ceil());
    if (_detik == 0) return;
    _detak = Timer.periodic(const Duration(seconds: 1), (detak) {
      setState(() => _detik--);
      if (_detik == 0) detak.cancel();
    });
  }

  @override
  void dispose() {
    _detak?.cancel();
    super.dispose();
  }
}

/// Sisa kesempatan baru disebut saat tinggal sedikit.
String pesanSisaCoba(int sisa) => sisa <= 2 ? ' Sisa $sisa kali coba.' : '';
