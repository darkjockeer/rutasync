import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../dominio/entrega.dart';
import '../comun/punto_parada.dart';
import '../comun/tema.dart';
import '../demo/conexion_cubit.dart';
import 'trazado.dart';

/// El mapa de Santiago con la ruta y el camión en su última posición conocida.
class MapaRuta extends StatelessWidget {
  const MapaRuta({super.key, required this.entregas, this.compacto = false});

  final List<Entrega> entregas;
  final bool compacto;

  @override
  Widget build(BuildContext context) {
    final enLinea = context.watch<ConexionCubit>().state;
    final cortadaEn = context.read<ConexionCubit>().cortadaEn;
    final cerradas = entregas.where((e) => !e.pendiente).length;
    final diametro = compacto ? 22.0 : 30.0;

    return Semantics(
      label:
          'Mapa de la ruta: $cerradas de ${entregas.length} paradas cerradas',
      child: AspectRatio(
        aspectRatio: 2,
        child: LayoutBuilder(builder: (context, limites) {
          final trazado = Trazado(limites.biggest);
          return TweenAnimationBuilder<double>(
            tween: Tween(end: _avance(entregas)),
            duration: const Duration(milliseconds: 1200),
            curve: Curves.easeInOutCubic,
            child: _Fondo(enLinea: enLinea),
            builder: (_, avance, fondo) => Stack(children: [
              Positioned.fill(child: fondo!),
              Positioned.fill(
                child: CustomPaint(
                  painter: _PintorRuta(
                      trazado, entregas, avance, compacto ? .65 : 1),
                ),
              ),
              for (final e in entregas)
                Positioned.fromRect(
                  rect: Rect.fromCircle(
                      center: trazado.parada(e.orden), radius: diametro / 2),
                  child: PuntoParada(entrega: e, diametro: diametro),
                ),
              _Camion(
                punta: trazado.posicion(avance),
                mapa: limites.biggest,
                tamano: compacto ? 32 : 46,
                aviso: enLinea || cortadaEn == null
                    ? null
                    : 'Sin contacto desde las ${hora(cortadaEn)}',
              ),
            ]),
          );
        }),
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

/// Sin contacto con el repartidor, el mapa pierde color.
class _Fondo extends StatelessWidget {
  const _Fondo({required this.enLinea});

  final bool enLinea;

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
        tween: Tween(end: enLinea ? 1 : .3),
        duration: const Duration(milliseconds: 700),
        child: Image.asset('assets/mapa/santiago.webp',
            fit: BoxFit.fill, filterQuality: FilterQuality.medium),
        builder: (_, color, mapa) => ColorFiltered(
          colorFilter: ColorFilter.matrix(_saturacion(color)),
          child: mapa,
        ),
      );
}

List<double> _saturacion(double s) {
  final r = .2126 * (1 - s);
  final g = .7152 * (1 - s);
  final b = .0722 * (1 - s);
  return [
    ...[r + s, g, b, 0, 0],
    ...[r, g + s, b, 0, 0],
    ...[r, g, b + s, 0, 0],
    ...[0, 0, 0, 1, 0],
  ];
}

class _PintorRuta extends CustomPainter {
  _PintorRuta(this.trazado, this.entregas, this.avance, this.escala);

  final Trazado trazado;
  final List<Entrega> entregas;
  final double avance;
  final double escala;

  @override
  void paint(Canvas canvas, Size size) {
    Paint linea(Color color, double ancho) => Paint()
      ..color = color
      ..strokeWidth = ancho * escala
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    for (final tramo in trazado.tramos) {
      canvas.drawPath(tramo, linea(Colors.white, 9));
    }
    for (final tramo in trazado.tramos) {
      canvas.drawPath(tramo, linea(Paleta.rutaPendiente, 5));
    }
    for (var i = 0; i < avance && i < entregas.length; i++) {
      final color = entregas[i].hechaSinSenal ? Paleta.sinSenal : Paleta.ruta;
      final parte = (avance - i).clamp(0.0, 1.0);
      canvas.drawPath(trazado.recorrido(i, parte), linea(color, 5));
    }
  }

  @override
  bool shouldRepaint(_PintorRuta anterior) =>
      anterior.avance != avance ||
      anterior.entregas != entregas ||
      anterior.trazado != trazado;
}

/// El camión sobre su punto del mapa. Con [aviso], se pone amarillo y lo dice.
class _Camion extends StatelessWidget {
  const _Camion({
    required this.punta,
    required this.mapa,
    required this.tamano,
    required this.aviso,
  });

  final Offset punta;
  final Size mapa;
  final double tamano;
  final String? aviso;

  @override
  Widget build(BuildContext context) {
    final sinSenal = aviso != null;
    final aLaDerecha = punta.dx < mapa.width * .6;
    final centro = punta.translate(0, -tamano * .5 - 11);
    return Positioned.fill(
      child: Stack(children: [
        Positioned.fromRect(
          rect: Rect.fromCenter(
              center: punta.translate(0, -9), width: 14, height: 8),
          child: const CustomPaint(painter: _PintorPunta()),
        ),
        Positioned.fromRect(
          rect: Rect.fromCircle(center: centro, radius: tamano / 2),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 400),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: sinSenal ? Paleta.sinSenal : Paleta.tinta,
              border: Border.all(color: Colors.white, width: 3),
              boxShadow: [
                BoxShadow(
                  color: Paleta.tinta.withValues(alpha: .35),
                  blurRadius: 14,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: Icon(Icons.local_shipping,
                size: tamano * .52,
                color: sinSenal ? Paleta.tinta : Colors.white),
          ),
        ),
        Positioned(
          top: centro.dy - 15,
          left: aLaDerecha ? centro.dx + tamano / 2 + 8 : null,
          right: aLaDerecha ? null : mapa.width - centro.dx + tamano / 2 + 8,
          child: AnimatedOpacity(
            opacity: sinSenal ? 1 : 0,
            duration: const Duration(milliseconds: 400),
            child: Container(
              height: 30,
              alignment: Alignment.center,
              padding: const EdgeInsets.symmetric(horizontal: 11),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(5),
                boxShadow: [
                  BoxShadow(
                    color: Paleta.tinta.withValues(alpha: .18),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Text(aviso ?? '',
                  style: const TextStyle(
                      fontSize: 14, fontWeight: FontWeight.w600)),
            ),
          ),
        ),
      ]),
    );
  }
}

class _PintorPunta extends CustomPainter {
  const _PintorPunta();

  @override
  void paint(Canvas canvas, Size size) => canvas.drawPath(
        Path()
          ..addPolygon([
            Offset.zero,
            Offset(size.width, 0),
            Offset(size.width / 2, size.height),
          ], true),
        Paint()..color = Colors.white,
      );

  @override
  bool shouldRepaint(_PintorPunta anterior) => false;
}
