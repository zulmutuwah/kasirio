import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'aplikasi/gerbang.dart';
import 'tampilan/tampilan.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  LicenseRegistry.addLicense(() async* {
    yield LicenseEntryWithLineBreaks(const [
      'Plus Jakarta Sans',
    ], await rootBundle.loadString('assets/huruf/OFL.txt'));
  });
  runApp(const ProviderScope(child: AplikasiKasir(Gerbang())));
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
