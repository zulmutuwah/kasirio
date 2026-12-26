import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

import 'contoh/halaman_contoh.dart';
import 'tampilan/tampilan.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  LicenseRegistry.addLicense(() async* {
    yield LicenseEntryWithLineBreaks(const [
      'Plus Jakarta Sans',
    ], await rootBundle.loadString('assets/huruf/OFL.txt'));
  });
  runApp(const AplikasiKasir(HalamanPersiapan()));
}

class AplikasiKasir extends StatelessWidget {
  const AplikasiKasir(this.halaman, {super.key});

  final Widget halaman;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Kasirio',
      debugShowCheckedModeBanner: false,
      theme: temaKasirio(),
      locale: const Locale('id'),
      supportedLocales: const [Locale('id')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      home: halaman,
    );
  }
}

/// Halaman sementara sampai layar toko baru selesai dibuat.
class HalamanPersiapan extends StatelessWidget {
  const HalamanPersiapan({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: lebarSatuTugas),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  ExcludeSemantics(
                    child: SvgPicture.asset(
                      'assets/logo/ikon-aplikasi.svg',
                      width: 64,
                      height: 64,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text('Kasirio', style: Huruf.judulHalaman),
                  const SizedBox(height: 6),
                  Text(
                    'Aplikasi sedang disiapkan dan belum bisa dipakai jualan.',
                    textAlign: TextAlign.center,
                    style: Huruf.isi,
                  ),
                  const SizedBox(height: 24),
                  Tombol(
                    'Lihat contoh tampilan',
                    ditekan: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => const HalamanContoh(),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
