import 'dart:async';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

/// Carga las tipografías reales, para que las pruebas midan los textos igual
/// que la app.
Future<void> testExecutable(FutureOr<void> Function() pruebas) async {
  TestWidgetsFlutterBinding.ensureInitialized();
  const fuentes = {
    'Barlow': ['Barlow_400Regular', 'Barlow_600SemiBold'],
    'BarlowSemiCondensed': [
      'BarlowSemiCondensed_600SemiBold',
      'BarlowSemiCondensed_700Bold',
    ],
  };
  for (final MapEntry(key: familia, value: archivos) in fuentes.entries) {
    final cargador = FontLoader(familia);
    for (final archivo in archivos) {
      final bytes = File('assets/fuentes/$archivo.ttf').readAsBytesSync();
      cargador.addFont(Future.value(ByteData.sublistView(bytes)));
    }
    await cargador.load();
  }
  await pruebas();
}
