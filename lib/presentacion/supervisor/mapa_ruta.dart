import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';

import '../../dominio/entrega.dart';
import '../comun/tema.dart';

/// Mapa esquemático de la ruta, dibujado a mano con un CustomPainter.
class MapaRuta extends StatelessWidget {
  const MapaRuta({super.key, required this.entregas});

  final List<Entrega> entregas;

  @override
  Widget build(BuildContext context) {
    final cerradas = entregas.where((e) => !e.pendiente).length;
    return Semantics(
      label:
          'Mapa de la ruta: $cerradas de ${entregas.length} paradas cerradas',
      child: TweenAnimationBuilder<double>(
        tween: Tween(end: _avance(entregas)),
        duration: const Duration(milliseconds: 900),
        curve: Curves.easeInOutCubic,
        builder: (_, avance, __) => CustomPaint(
          size: Size.infinite,
          painter: _PintorMapa(entregas, avance),
        ),
      ),
    );
  }
}

/// Índice de la última parada cerrada, contando desde 1.
double _avance(List<Entrega> entregas) {
  final i = entregas.lastIndexWhere((e) =>
      e.estado == EstadoEntrega.entregada || e.estado == EstadoEntrega.fallida);
  return i + 1.0;
}

class _PintorMapa extends CustomPainter {
  _PintorMapa(this.entregas, this.avance);

  final List<Entrega> entregas;
  final double avance;

  @override
  void paint(Canvas canvas, Size size) {
    _calles(canvas, size);
    if (entregas.isEmpty) return;

    final paradas = [
      for (final e in entregas) Offset(e.x * size.width, e.y * size.height),
    ];
    final bodega = Offset(paradas.first.dx, size.height * 1.1);
    final puntos = [bodega, ...paradas];

    // Camino con esquinas redondeadas y la distancia hasta cada parada.
    final camino = Path()..moveTo(puntos.first.dx, puntos.first.dy);
    final hasta = <double>[0];
    for (var i = 1; i < puntos.length; i++) {
      hasta.add(hasta.last + (puntos[i] - puntos[i - 1]).distance);
      camino.lineTo(puntos[i].dx, puntos[i].dy);
    }
    final medida = camino.computeMetrics().first;
    final tramo = avance.floor().clamp(0, hasta.length - 1);
    final proximo = math.min(tramo + 1, hasta.length - 1);
    final recorrido =
        ui.lerpDouble(hasta[tramo], hasta[proximo], avance - tramo)!;

    Paint linea(Color color, double ancho) => Paint()
      ..color = color
      ..strokeWidth = ancho
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    canvas.drawPath(camino, linea(Paleta.berma, 14));
    canvas.drawPath(
        medida.extractPath(0, recorrido), linea(Paleta.amarillo, 14));
    for (var d = recorrido + 12; d < medida.length; d += 20) {
      canvas.drawPath(medida.extractPath(d, math.min(d + 9, medida.length)),
          linea(Paleta.grava, 2));
    }

    for (var i = 0; i < entregas.length; i++) {
      _parada(canvas, paradas[i], entregas[i]);
    }

    final posicion = medida.getTangentForOffset(recorrido)?.position;
    if (posicion != null && recorrido > 0) _camion(canvas, posicion);
  }

  void _calles(Canvas canvas, Size size) {
    final calle = Paint()
      ..color = Paleta.berma.withValues(alpha: .38)
      ..strokeWidth = 5;
    for (final x in const [.10, .24, .44, .66, .90]) {
      canvas.drawLine(Offset(x * size.width, 0),
          Offset(x * size.width, size.height), calle);
    }
    for (final y in const [.20, .48, .58, .78]) {
      canvas.drawLine(Offset(0, y * size.height),
          Offset(size.width, y * size.height), calle);
    }
  }

  void _parada(Canvas canvas, Offset centro, Entrega e) {
    final color = e.enRevision
        ? Paleta.violetaClaro
        : e.pendiente
            ? Paleta.papel
            : e.estado.sobreAsfalto;
    canvas.drawCircle(centro, 17, Paint()..color = Paleta.calzada);
    canvas.drawCircle(centro, 14, Paint()..color = color);
    if (e.pendiente) {
      _texto(canvas, '${e.orden}', centro, senal(16, color: Paleta.tinta));
    } else {
      _icono(canvas, e.estado.icono, centro, 18);
    }
  }

  void _camion(Canvas canvas, Offset p) {
    final centro = p - const Offset(0, 34);
    final caja = RRect.fromRectAndRadius(
        Rect.fromCenter(center: centro, width: 38, height: 26),
        const Radius.circular(8));
    canvas.drawRRect(caja, Paint()..color = Paleta.amarillo);
    _icono(canvas, Icons.local_shipping, centro, 19);
  }

  void _icono(Canvas canvas, IconData icono, Offset centro, double tamano) =>
      _texto(
        canvas,
        String.fromCharCode(icono.codePoint),
        centro,
        TextStyle(
            fontFamily: icono.fontFamily,
            fontSize: tamano,
            height: 1,
            color: Paleta.tinta),
      );

  void _texto(Canvas canvas, String texto, Offset centro, TextStyle estilo) {
    final pintor = TextPainter(
      text: TextSpan(text: texto, style: estilo),
      textDirection: TextDirection.ltr,
    )..layout();
    pintor.paint(canvas, centro - Offset(pintor.width / 2, pintor.height / 2));
    pintor.dispose();
  }

  @override
  bool shouldRepaint(_PintorMapa anterior) =>
      anterior.avance != avance || anterior.entregas != entregas;
}
