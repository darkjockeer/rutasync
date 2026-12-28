import 'package:material_ui/material_ui.dart';

import '../../dominio/entrega.dart';

/// Colores tomados de la calle: asfalto, línea amarilla y señales.
abstract final class Paleta {
  static const asfalto = Color(0xFF15191F);
  static const calzada = Color(0xFF1E242D);
  static const berma = Color(0xFF2C3541);
  static const grava = Color(0xFF9AA6B5);
  static const papel = Color(0xFFF6F4EF);
  static const papelBorde = Color(0xFFDFDBD1);
  static const tinta = Color(0xFF15191F);
  static const tintaSuave = Color(0xFF5B6472);
  static const amarillo = Color(0xFFFFC42E);
  static const verde = Color(0xFF14774A);
  static const verdeClaro = Color(0xFF55D394);
  static const rojo = Color(0xFFC2352D);
  static const rojoClaro = Color(0xFFFF8A80);
  static const violetaClaro = Color(0xFFC3B1FF);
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
  final forma = RoundedRectangleBorder(borderRadius: BorderRadius.circular(10));
  return ThemeData(
    fontFamily: 'Barlow',
    colorScheme: ColorScheme.fromSeed(seedColor: Paleta.amarillo).copyWith(
      primary: Paleta.tinta,
      onPrimary: Paleta.papel,
      secondary: Paleta.amarillo,
      surface: Paleta.papel,
      onSurface: Paleta.tinta,
      error: Paleta.rojo,
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size(0, 48),
        shape: forma,
        textStyle: senal(17),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(0, 44),
        shape: forma,
        textStyle: senal(16),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        minimumSize: const Size(0, 44),
        shape: forma,
        textStyle: senal(16),
      ),
    ),
  );
}

String hora(DateTime f) => '${_dos(f.hour)}:${_dos(f.minute)}';

String duracion(Duration d) => d.inMinutes >= 1
    ? '${d.inMinutes} min ${d.inSeconds % 60} s'
    : '${d.inSeconds} s';

String _dos(int n) => n.toString().padLeft(2, '0');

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

  Color get sobrePapel => switch (this) {
        EstadoEntrega.pendiente => Paleta.tintaSuave,
        EstadoEntrega.entregada => Paleta.verde,
        EstadoEntrega.fallida => Paleta.rojo,
        EstadoEntrega.cancelada => Paleta.tintaSuave,
      };

  Color get sobreAsfalto => switch (this) {
        EstadoEntrega.pendiente => Paleta.berma,
        EstadoEntrega.entregada => Paleta.verdeClaro,
        EstadoEntrega.fallida => Paleta.rojoClaro,
        EstadoEntrega.cancelada => Paleta.grava,
      };
}
