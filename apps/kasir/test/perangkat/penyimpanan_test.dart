import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kasir/perangkat/penyimpanan.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('folder data diminta ke Android', () async {
    const saluran = MethodChannel('com.kasirio.kasir/penyimpanan');
    final kurir =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    kurir.setMockMethodCallHandler(
      saluran,
      (panggilan) async => panggilan.method == 'folderData' ? '/data/x' : null,
    );
    addTearDown(() => kurir.setMockMethodCallHandler(saluran, null));
    expect(await folderData(), '/data/x');
  });

  test('data toko tidak ikut cadangan otomatis Android', () {
    const folder = 'android/app/src/main';
    expect(
      File('$folder/AndroidManifest.xml').readAsStringSync(),
      contains('android:allowBackup="false"'),
    );
    expect(
      File('$folder/kotlin/com/kasirio/kasir/MainActivity.kt')
          .readAsStringSync(),
      contains('noBackupFilesDir'),
    );
  });
}
