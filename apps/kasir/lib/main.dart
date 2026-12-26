import 'package:material_ui/material_ui.dart';

void main() {
  runApp(const AplikasiKasir());
}

class AplikasiKasir extends StatelessWidget {
  const AplikasiKasir({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      title: 'Kasirio',
      debugShowCheckedModeBanner: false,
      home: HalamanPersiapan(),
    );
  }
}

/// Halaman sementara sampai layar toko baru selesai dibuat.
class HalamanPersiapan extends StatelessWidget {
  const HalamanPersiapan({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              spacing: 8,
              children: [
                Text(
                  'Kasirio',
                  style: TextStyle(fontSize: 28, fontWeight: FontWeight.w700),
                ),
                Text(
                  'Aplikasi sedang disiapkan dan belum bisa dipakai jualan.',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 16),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
