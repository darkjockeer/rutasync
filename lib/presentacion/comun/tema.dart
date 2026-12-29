import 'package:material_ui/material_ui.dart';

import '../../dominio/entrega.dart';

/// Un color por significado: azul es la ruta, amarillo es trabajar sin señal.
abstract final class Paleta {
  static const tinta = Color(0xFF13213A);
  static const gris = Color(0xFF5A687C);
  static const borde = Color(0xFFA9B4C2);
  static const linea = Color(0xFFDCE2E9);
  static const fondo = Color(0xFFEEF1F4);
  static const ruta = Color(0xFF1F4FD8);
  static const rutaPendiente = Color(0xFF92A9E6);
  static const sinSenal = Color(0xFFF5A800);
  static const sinSenalTexto = Color(0xFF8A5A00);
  static const verde = Color(0xFF14774A);
  static const rojo = Color(0xFFC2352D);
  static const violeta = Color(0xFF6B46C1);
  static const cancelada = Color(0xFF7A8798);
}

/// Letra angosta de señalética, para títulos y números.
TextStyle senal(double tamano, {Color? color, double alto = 1.1}) => TextStyle(
      fontFamily: 'BarlowSemiCondensed',
      fontWeight: FontWeight.w700,
      fontSize: tamano,
      height: alto,
      color: color,
    );

ThemeData temaRutaSync() {
  final forma = RoundedRectangleBorder(borderRadius: BorderRadius.circular(8));
  return ThemeData(
    fontFamily: 'Barlow',
    scaffoldBackgroundColor: Colors.white,
    textTheme: const TextTheme(
      bodyLarge: TextStyle(letterSpacing: 0),
      bodyMedium: TextStyle(letterSpacing: 0, fontSize: 15),
    ),
    colorScheme: ColorScheme.fromSeed(seedColor: Paleta.ruta).copyWith(
      primary: Paleta.ruta,
      onPrimary: Colors.white,
      surface: Colors.white,
      onSurface: Paleta.tinta,
      error: Paleta.rojo,
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size(0, 50),
        shape: forma,
        textStyle: senal(18),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: Paleta.tinta,
        side: const BorderSide(color: Paleta.tinta, width: 1.5),
        minimumSize: const Size(0, 44),
        shape: forma,
        textStyle: senal(17),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: Paleta.tinta,
        minimumSize: const Size(0, 44),
        shape: forma,
        textStyle: senal(17),
      ),
    ),
  );
}

String hora(DateTime f) => '${_dos(f.hour)}:${_dos(f.minute)}';

String duracion(Duration d) => d.inMinutes >= 1
    ? '${d.inMinutes} min ${d.inSeconds % 60} s'
    : '${d.inSeconds} s';

String _dos(int n) => n.toString().padLeft(2, '0');

String bultos(int n) => n == 1 ? '1 bulto' : '$n bultos';

extension EstadoVisual on EstadoEntrega {
  String get nombre => switch (this) {
        EstadoEntrega.pendiente => 'Pendiente',
        EstadoEntrega.entregada => 'Entregada',
        EstadoEntrega.fallida => 'No entregada',
        EstadoEntrega.cancelada => 'Cancelada',
      };

  IconData get icono => switch (this) {
        EstadoEntrega.pendiente => Icons.schedule,
        EstadoEntrega.entregada => Icons.check,
        EstadoEntrega.fallida => Icons.close,
        EstadoEntrega.cancelada => Icons.block,
      };

  Color get color => switch (this) {
        EstadoEntrega.pendiente => Paleta.gris,
        EstadoEntrega.entregada => Paleta.verde,
        EstadoEntrega.fallida => Paleta.rojo,
        EstadoEntrega.cancelada => Paleta.cancelada,
      };
}
